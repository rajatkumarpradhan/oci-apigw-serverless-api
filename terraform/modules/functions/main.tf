# OCI Functions application in the private subnet, plus one function. The
# image is a placeholder until a real image is pushed to OCIR; the secret
# OCID is passed as configuration, never as a literal value.

resource "oci_functions_application" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.name_prefix}-app"
  subnet_ids     = var.subnet_ids
  freeform_tags  = var.freeform_tags
}

resource "oci_functions_function" "api" {
  application_id = oci_functions_application.this.id
  display_name   = "${var.name_prefix}-handler"
  memory_in_mbs  = var.memory_in_mbs

  source_details {
    source_type = "CONTAINER_IMAGE"
    image       = var.image
  }

  config = {
    "SECRET_OCID" = var.secret_ocid
  }

  freeform_tags = var.freeform_tags
}

output "test_surface" {
  value = {
    memory_mb     = var.memory_in_mbs
    app_id        = oci_functions_application.this.id
    function_id   = oci_functions_function.api.id
    subnet_count  = length(var.subnet_ids)
    config_secret = var.secret_ocid
  }
}
