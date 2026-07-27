provider "aws" {
  region = "us-west-2"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "sites" {
  source = "../.."

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  domain           = "example.com"
  hosted_zone_id   = "Z0123456789EXAMPLE"
  create_root_site = true

  # Enable only after reviewing existing records in the zone.
  create_dns_records = false
}
