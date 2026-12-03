variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the network."
}

variable "name_prefix" {
  type        = string
  description = "Prefix for display names."
}

variable "vcn_cidr" {
  type        = string
  default     = "10.40.0.0/16"
  description = "VCN CIDR block."
}

variable "gateway_subnet_cidr" {
  type        = string
  default     = "10.40.1.0/24"
  description = "Public subnet for the API gateway endpoint."
}

variable "functions_subnet_cidr" {
  type        = string
  default     = "10.40.2.0/24"
  description = "Private subnet for the functions application."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
