variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the functions application."
}

variable "name_prefix" {
  type        = string
  description = "Prefix for display names."
}

variable "subnet_ids" {
  type        = list(string)
  description = "Private subnets the application runs in."
}

variable "image" {
  type        = string
  description = "Function image reference, e.g. <region>.ocir.io/<ns>/hello:1.0.0 (placeholder until pushed)."
}

variable "memory_in_mbs" {
  type        = number
  default     = 256
  description = "Function memory in MB."

  validation {
    condition     = var.memory_in_mbs >= 128 && var.memory_in_mbs <= 2048
    error_message = "memory must be between 128 and 2048 MB."
  }
}

variable "secret_ocid" {
  type        = string
  description = "Vault secret OCID injected as config for the function."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
