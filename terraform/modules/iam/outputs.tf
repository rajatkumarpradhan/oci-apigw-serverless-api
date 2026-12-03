output "dynamic_group_id" {
  value       = oci_identity_dynamic_group.functions.id
  description = "OCID of the functions dynamic group."
}

output "policy_id" {
  value       = oci_identity_policy.functions.id
  description = "OCID of the functions policy."
}
