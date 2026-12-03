output "gateway_id" {
  value       = oci_apigateway_gateway.this.id
  description = "OCID of the API gateway."
}

output "deployment_id" {
  value       = oci_apigateway_deployment.api.id
  description = "OCID of the API deployment."
}
