variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the vault and key."
}

variable "name_prefix" {
  type        = string
  description = "Prefix for display names."
}

variable "vault_type" {
  type        = string
  default     = "DEFAULT"
  description = "KMS vault type: DEFAULT (virtual private vault is a paid tier)."

  validation {
    condition     = contains(["DEFAULT"], var.vault_type)
    error_message = "only the DEFAULT vault type is in scope (free tier)."
  }
}

variable "secret_name" {
  type        = string
  default     = "api-config"
  description = "Name of the application secret."

  validation {
    condition     = can(regex("^[a-zA-Z0-9-_]+$", var.secret_name))
    error_message = "secret name may only contain letters, digits, dash and underscore."
  }
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
