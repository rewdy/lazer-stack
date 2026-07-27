# Deployment and operations guide

This module creates the AWS resources, but the consuming repository owns the
Terraform backend, credentials, deployment pipeline, and site content uploads.

## AWS provider setup

CloudFront requires its ACM certificate to exist in `us-east-1`, even when the
S3 bucket and other resources are in another region. Every consumer must pass a
normal AWS provider and an aliased `us_east_1` provider to the module:

```hcl
provider "aws" {
  region = "us-west-2"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "sites" {
  source = "..."

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}
```

The deploying identity needs permissions for ACM in `us-east-1`, Route 53 when
zones or records are managed, S3 bucket configuration, CloudFront, and IAM
policy-document-backed S3 bucket policies.

## Route 53 choices

For an existing public hosted zone, set `hosted_zone_id`. The module will use
that zone and will not create the zone itself.

For a new zone, omit `hosted_zone_id`. After the first apply, copy the
`hosted_zone_name_servers` output to the domain registrar. Until the registrar
delegates those name servers, the zone is not authoritative on the public
internet.

Certificate-validation records are created automatically in the selected zone.
The module uses `allow_overwrite = true` for those records because ACM may
return a record that already exists. Public site A/AAAA records are separate
and are controlled by `create_dns_records`.

## DNS migration safety

Leave `create_dns_records = false` while inspecting an existing zone. Before
enabling it, check for records at:

- The apex, `example.com`.
- `www.example.com`.
- The wildcard, `*.example.com`.

An exact record such as `app.example.com` takes precedence over the wildcard.
Migrate or remove an old exact record only after testing the replacement
distribution. Unrelated records remain unmanaged by this module.

## S3 content layout

The root site uses the root bucket directly:

```text
s3://<root-bucket>/index.html
s3://<root-bucket>/404.html
s3://<root-bucket>/assets/...
```

Wildcard sites use one prefix per hostname label:

```text
s3://<wildcard-bucket>/app/index.html
s3://<wildcard-bucket>/app/assets/app.js
```

That content serves at `https://app.example.com/`. Upload site content with a
consumer-owned deployment identity; this module does not create upload users
or CI credentials.

## Existing buckets

To use an existing bucket, set its name and set the corresponding
`create_*_bucket` value to `false`:

```hcl
root_bucket_name   = "existing-root-bucket"
create_root_bucket = false
```

The module will manage ownership controls, public-access blocking, versioning,
and the bucket policy needed by CloudFront. Review the plan carefully because
these settings may differ from the bucket's current configuration. The module
does not delete existing objects, but bucket deletion can still be blocked by
AWS if content remains.

## ACM and CloudFront rollout

The first apply creates the certificate, validation records, OAC, S3 policy,
CloudFront Function, and distribution. ACM validation and CloudFront deployment
are asynchronous and may take several minutes. Wait for the certificate to show
`ISSUED` and the distribution to show `Deployed` before testing DNS.

The root distribution redirects `www.example.com` to the apex. The wildcard
distribution expects a hostname-safe single label such as `app`; it does not
route nested names such as `team.app.example.com`.

## Existing infrastructure migration

This module targets new deployments. For an existing deployment, use a separate
migration branch and compare a plan before importing anything. Importing a
hosted zone or bucket does not automatically make every existing DNS record or
S3 setting safe to manage. Existing CloudFront distributions should not be
replaced in place without a tested cutover plan because aliases and certificates
can create conflicts.

## Verification checklist

After deployment:

1. Confirm the certificate is issued in `us-east-1`.
2. Confirm both distributions are `Deployed`.
3. Confirm the registrar points to the module-created zone, when applicable.
4. Confirm the expected A/AAAA aliases exist if `create_dns_records` is enabled.
5. Upload a root site or wildcard site prefix.
6. Test `/`, an extensionless SPA path, an asset path, and a missing path.
7. Inspect CloudFront response headers and logs if routing behaves unexpectedly.

## Install and configure lazer-cli

[`lazer-cli`](https://github.com/rewdy/lazer-cli) is the companion CLI for
publishing sites into the wildcard S3 bucket and wildcard CloudFront
distribution. It does not create or modify infrastructure.

Install it from Git with Bun after the Terraform deployment is complete:

```bash
bun install -g https://github.com/rewdy/lazer-cli
lazer --help
```

Configure AWS credentials through the normal AWS SDK credential chain, or use
an AWS profile. For example:

```bash
aws configure --profile my-site-deployer
```

The deployer needs permission to upload, list, delete, and read object versions
under the wildcard bucket, plus permission to create CloudFront invalidations.
Those application-deployment permissions should generally be narrower than the
Terraform permissions used to create the infrastructure.

Configure the CLI from the Terraform outputs:

```bash
lazer config --configure \
  --base-domain example.com \
  --bucket "$(terraform output -raw wildcard_bucket_name)" \
  --distribution-id "$(terraform output -raw wildcard_distribution_id)" \
  --region us-west-2 \
  --profile my-site-deployer
```

The shared configuration is saved locally at `~/.config/lazer.json`. The
`--region` value is the S3 bucket's region, not the CloudFront region;
CloudFront is queried through `us-east-1` internally.

Use the wildcard outputs even when the root site is enabled. The CLI is for
subdomain sites only; it should not be pointed at the root-site bucket or root
CloudFront distribution.

From a site project:

```bash
lazer init
lazer deploy ./dist --domain app.example.com
lazer status app.example.com --health-check
```

`lazer init` writes a project-local `lazer.config.json`. Deployment uploads
files under the `app/` S3 prefix, invalidates `/app/*`, and serves the result at
`https://app.example.com`. The CLI only accepts one safe subdomain label, so
`team.app.example.com` is not supported by the wildcard router. Additional
commands include `lazer list`, `lazer remove`, and `lazer rollback`.
