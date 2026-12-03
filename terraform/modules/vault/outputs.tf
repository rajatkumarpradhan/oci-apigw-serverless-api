output "vault_id" {
  value       = oci_kms_vault.this.id
  description = "OCID of the KMS vault."
}

output "key_id" {
  value       = oci_kms_key.this.id
  description = "OCID of the AES key."
}

output "secret_id" {
  value       = oci_vault_secret.api_config.id
  description = "OCID of the application secret."
}
