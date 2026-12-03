variable "compartment_ocid" {
  type        = string
  description = "Compartment where policies are attached."
}

variable "tenancy_ocid" {
  type        = string
  description = "Tenancy OCID (dynamic groups live at tenancy level)."
}

variable "name_prefix" {
  type        = string
  description = "Prefix for display names."
}

variable "functions_app_id" {
  type        = string
  description = "Functions application OCID for the dynamic group rule."
}

variable "secret_name" {
  type        = string
  description = "Name of the single secret functions may read."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
