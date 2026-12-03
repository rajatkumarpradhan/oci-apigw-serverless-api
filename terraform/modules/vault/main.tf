# KMS vault (DEFAULT type, free tier), one AES-256 key and one BASE64 secret.
# The secret VALUE is a placeholder: rotate it with a real value out of band.
# Terraform state would hold it, so the real value must never be committed.

resource "oci_kms_vault" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.name_prefix}-vault"
  vault_type     = var.vault_type
  freeform_tags  = var.freeform_tags
}

resource "oci_kms_key" "this" {
  compartment_id      = var.compartment_ocid
  display_name        = "${var.name_prefix}-key"
  management_endpoint = oci_kms_vault.this.management_endpoint

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  freeform_tags = var.freeform_tags
}

resource "oci_vault_secret" "api_config" {
  compartment_id = var.compartment_ocid
  vault_id       = oci_kms_vault.this.id
  key_id         = oci_kms_key.this.id
  secret_name    = var.secret_name
  description    = "Application configuration secret; rotate with the real value out of band"

  secret_content {
    content_type = "BASE64"
    # Placeholder for "change-me" in base64. Rotate before any real use.
    content = "Y2hhbmdlLW1l"
  }

  freeform_tags = var.freeform_tags
}

output "test_surface" {
  value = {
    vault_type     = "DEFAULT"
    key_algorithm  = "AES"
    key_length     = 32
    content_type   = "BASE64"
    secret_id      = oci_vault_secret.api_config.id
    key_id         = oci_kms_key.this.id
    secret_vault   = oci_vault_secret.api_config.vault_id
    secret_key_ref = oci_vault_secret.api_config.key_id
    vault_id       = oci_kms_vault.this.id
  }
}
