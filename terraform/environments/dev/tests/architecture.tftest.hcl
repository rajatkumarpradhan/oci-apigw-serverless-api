# Offline architecture tests. The OCI provider is mocked: no credentials, no
# network, no cloud resources. Plan-phase runs assert literal module settings;
# the apply-phase run asserts cross-resource wiring.

mock_provider "oci" {}

variables {
  region           = "ap-mumbai-1"
  tenancy_ocid     = "ocid1.tenancy.oc1..tftest"
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_email      = "alerts@example.com"
  function_image   = "bom.ocir.io/tftest/serverless-api:0.1.0"
}

run "functions_subnet_is_private" {
  command = plan

  assert {
    condition     = module.network.test_surface.functions_private && module.network.test_surface.private_no_internet
    error_message = "functions subnet must be private with no internet ingress"
  }

  assert {
    condition     = module.network.test_surface.gateway_https_only
    error_message = "public subnet must allow HTTPS ingress only"
  }
}

run "gateway_is_public_with_rate_limit" {
  command = plan

  assert {
    condition     = module.apigateway.test_surface.endpoint_type == "PUBLIC"
    error_message = "gateway endpoint type must be PUBLIC for this design"
  }

  assert {
    condition     = module.apigateway.test_surface.rate_limit == 100
    error_message = "deployment must enforce a rate limit"
  }

  assert {
    condition     = module.apigateway.test_surface.route_count == 2
    error_message = "deployment must expose exactly the designed routes"
  }
}

run "routes_use_functions_backend" {
  command = plan

  assert {
    condition     = module.apigateway.test_surface.backend_type == "ORACLE_FUNCTIONS_BACKEND"
    error_message = "routes must invoke the OCI Functions backend"
  }
}

run "vault_is_free_tier_with_aes_key" {
  command = plan

  assert {
    condition     = module.vault.test_surface.vault_type == "DEFAULT"
    error_message = "vault type must be DEFAULT (free tier)"
  }

  assert {
    condition     = module.vault.test_surface.key_algorithm == "AES" && module.vault.test_surface.key_length == 32
    error_message = "key must be AES-256"
  }

  assert {
    condition     = module.vault.test_surface.content_type == "BASE64"
    error_message = "secret content must be base64 encoded"
  }
}

run "iam_is_least_privilege" {
  command = plan

  assert {
    condition     = module.iam.test_surface.statement_count == 2
    error_message = "policy must contain exactly the two scoped statements"
  }

  assert {
    condition     = module.iam.test_surface.scoped_to_name == "api-config"
    error_message = "secret read access must be scoped to the named secret"
  }
}

run "alarms_cover_errors_and_latency" {
  command = plan

  assert {
    condition     = module.observability.test_surface.alarm_count == 2 && module.observability.test_surface.both_enabled
    error_message = "both gateway alarms must be enabled"
  }

  assert {
    condition     = module.observability.test_surface.namespace == "oci_apigateway"
    error_message = "alarms must read the built-in oci_apigateway metric namespace"
  }

  assert {
    condition     = module.observability.test_surface.err_severity == "CRITICAL" && module.observability.test_surface.lat_severity == "WARNING"
    error_message = "error alarm CRITICAL, latency alarm WARNING"
  }
}

run "wiring_apply" {
  command = apply

  assert {
    condition     = module.apigateway.test_surface.deployment_gw == module.apigateway.test_surface.gateway_id
    error_message = "deployment must attach to the module's gateway"
  }

  assert {
    condition     = module.vault.test_surface.secret_vault == module.vault.test_surface.vault_id && module.vault.test_surface.secret_key_ref == module.vault.test_surface.key_id
    error_message = "secret must live in the module's vault encrypted with its key"
  }

  assert {
    condition     = contains(module.observability.test_surface.destinations, module.observability.test_surface.topic_id)
    error_message = "error alarm must deliver to the module's own topic"
  }
}
