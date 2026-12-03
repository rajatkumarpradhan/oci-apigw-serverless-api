output "application_id" {
  value       = oci_functions_application.this.id
  description = "OCID of the functions application."
}

output "function_id" {
  value       = oci_functions_function.api.id
  description = "OCID of the API handler function."
}
