variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the gateway."
}

variable "name_prefix" {
  type        = string
  description = "Prefix for display names."
}

variable "subnet_id" {
  type        = string
  description = "Subnet for the gateway endpoint."
}

variable "endpoint_type" {
  type        = string
  default     = "PUBLIC"
  description = "Gateway endpoint type: PUBLIC or PRIVATE."

  validation {
    condition     = contains(["PUBLIC", "PRIVATE"], var.endpoint_type)
    error_message = "endpoint_type must be PUBLIC or PRIVATE."
  }
}

variable "function_id" {
  type        = string
  description = "Backend function OCID for API routes."
}

variable "rate_limit_per_second" {
  type        = number
  default     = 100
  description = "Per-client request rate limit enforced by the deployment."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
