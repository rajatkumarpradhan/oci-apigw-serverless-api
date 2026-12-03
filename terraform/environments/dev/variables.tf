variable "region" {
  type        = string
  description = "Home or working OCI region, e.g. ap-mumbai-1."
}

variable "tenancy_ocid" {
  type        = string
  description = "Tenancy OCID (dynamic groups are created at tenancy level)."
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns all resources."
}

variable "alarm_email" {
  type        = string
  description = "Email address that receives API alerts."
}

variable "function_image" {
  type        = string
  description = "Function image reference (placeholder until pushed to OCIR)."
}

variable "name_prefix" {
  type        = string
  default     = "svlapi"
  description = "Prefix for display names."
}

variable "freeform_tags" {
  type = map(string)
  default = {
    project     = "oci-apigw-serverless-api"
    environment = "dev"
  }
  description = "Freeform tags applied to created resources."
}
