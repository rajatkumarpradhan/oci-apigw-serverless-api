output "gateway_id" {
  value       = module.apigateway.gateway_id
  description = "OCID of the API gateway."
}

output "function_id" {
  value       = module.functions.function_id
  description = "OCID of the API handler function."
}

output "secret_id" {
  value       = module.vault.secret_id
  description = "OCID of the application secret."
}
