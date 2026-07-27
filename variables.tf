variable "domain" {
  description = "The base public DNS name, such as example.com."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$", var.domain))
    error_message = "domain must be a lowercase fully-qualified DNS name, such as example.com."
  }
}

variable "hosted_zone_id" {
  description = "Existing public Route 53 hosted-zone ID. If null, the module creates a hosted zone."
  type        = string
  default     = null
  nullable    = true
}

variable "create_root_site" {
  description = "Whether to create the apex and www CloudFront distribution and its S3 origin."
  type        = bool
  default     = false
}

variable "create_wildcard_site" {
  description = "Whether to create the wildcard CloudFront distribution for *.domain."
  type        = bool
  default     = true
}

variable "create_dns_records" {
  description = "Whether to create public A and AAAA alias records for the enabled distributions."
  type        = bool
  default     = false
}

variable "root_bucket_name" {
  description = "S3 bucket name for the root site. When create_root_bucket is false, this must be an existing bucket."
  type        = string
  default     = null
  nullable    = true
}

variable "create_root_bucket" {
  description = "Whether the module creates and manages the root-site bucket."
  type        = bool
  default     = true
}

variable "wildcard_bucket_name" {
  description = "S3 bucket name for wildcard site content. When create_wildcard_bucket is false, this must be an existing bucket."
  type        = string
  default     = null
  nullable    = true
}

variable "create_wildcard_bucket" {
  description = "Whether the module creates and manages the wildcard-site bucket."
  type        = bool
  default     = true
}

variable "price_class" {
  description = "CloudFront price class for the distributions."
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_All", "PriceClass_100", "PriceClass_200"], var.price_class)
    error_message = "price_class must be PriceClass_All, PriceClass_100, or PriceClass_200."
  }
}

variable "tags" {
  description = "Tags applied to module-managed resources."
  type        = map(string)
  default     = {}
}
