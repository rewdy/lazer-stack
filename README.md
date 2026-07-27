# Terraform static-site CloudFront module

This module deploys private S3-backed CloudFront hosting for one base domain.
It supports an optional apex site and a wildcard SPA site at `*.example.com`.

The module can create a Route 53 hosted zone or use an existing public hosted
zone. Public A/AAAA records are opt-in. ACM DNS validation records are managed
automatically because CloudFront cannot use the certificate until it is issued.

## Quick start

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "sites" {
  source = "./path-to-this-module"

  providers = {
    aws          = aws
    aws.us_east_1 = aws.us_east_1
  }

  domain              = "example.com"
  create_root_site    = true
  create_dns_records  = true
  hosted_zone_id      = "Z0123456789EXAMPLE"
}
```

For a new hosted zone, omit `hosted_zone_id`, apply, and configure the output
`hosted_zone_name_servers` at the registrar. DNS validation records are still
created inside the new zone automatically.

## Wildcard site content

The wildcard distribution selects an S3 prefix from the hostname. For
`docs.example.com`, upload content like this:

```text
s3://<wildcard_bucket_name>/docs/index.html
s3://<wildcard_bucket_name>/docs/assets/app.js
```

The CloudFront Function maps `/` and extensionless SPA routes to that site's
`index.html`, while preserving paths with file extensions as assets.

## Important operational notes

- CloudFront certificates must be created in `us-east-1`; the module requires
  the `aws.us_east_1` provider alias.
- A module-created hosted zone is not authoritative until its name servers are
  configured at the registrar.
- `create_dns_records` defaults to `false` so existing zones are not changed
  unexpectedly. Review conflicting records before enabling it.
- CloudFront distributions and ACM certificates can take several minutes to
  deploy and validate.
- Existing S3 buckets can be used with `create_*_bucket = false` and the
  corresponding bucket name. The module will manage access controls, versioning,
  and the CloudFront bucket policy for that bucket.
- The module does not import existing CloudFront distributions or hosted zones.
  Existing resources should be imported into the consumer's state only after
  comparing the generated configuration and plan.

See the examples for managed-zone, existing-zone, wildcard-only, and
root-plus-wildcard configurations.

For registrar delegation, migration safety, existing buckets, permissions, and
post-deployment verification, see [`docs/operations.md`](docs/operations.md).

## Deploy sites with lazer-cli

[`lazer-cli`](https://github.com/rewdy/lazer-cli) is the companion deployment
tool for the wildcard distribution. Install it after the infrastructure has
finished deploying:

```bash
bun install -g https://github.com/rewdy/lazer-cli
lazer --help
```

The CLI needs AWS credentials from the normal AWS SDK credential chain or an
AWS profile. Configure credentials first, for example with `aws configure` or
your organization's role/profile setup.

Configure the CLI with the module outputs. Use the **wildcard** bucket and
**wildcard** distribution, not the optional root-site outputs:

```bash
terraform output wildcard_bucket_name
terraform output wildcard_distribution_id

lazer config --configure \
  --base-domain example.com \
  --bucket "$(terraform output -raw wildcard_bucket_name)" \
  --distribution-id "$(terraform output -raw wildcard_distribution_id)" \
  --region us-west-2
```

The CLI saves shared settings to `~/.config/lazer.json`. If the module-created
bucket is in another AWS region, pass that bucket's region with `--region`.
CloudFront API calls continue to use `us-east-1` automatically.

Then initialize and deploy a site from its project directory:

```bash
lazer init
lazer deploy ./dist --domain docs.example.com
lazer status docs.example.com --health-check
```

The CLI stores project-specific metadata in `lazer.config.json`; it uploads
the build to `<wildcard-bucket>/docs/` and invalidates only that site's
CloudFront prefix. See the CLI repository for its complete lifecycle commands.
