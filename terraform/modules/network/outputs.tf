output "vcn_id" {
  value       = oci_core_vcn.this.id
  description = "OCID of the VCN."
}

output "gateway_subnet_id" {
  value       = oci_core_subnet.gateway.id
  description = "OCID of the public gateway subnet."
}

output "functions_subnet_id" {
  value       = oci_core_subnet.functions.id
  description = "OCID of the private functions subnet."
}
