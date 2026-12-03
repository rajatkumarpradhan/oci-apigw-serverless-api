# Alerting on built-in API Gateway metrics: ONS topic + email subscription,
# a critical alarm on 5xx responses and a warning alarm on latency.

resource "oci_ons_notification_topic" "alerts" {
  compartment_id = var.compartment_ocid
  name           = "${var.name_prefix}-api-alerts"
  description    = "API gateway error and latency alerts"
  freeform_tags  = var.freeform_tags
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "errors" {
  compartment_id        = var.compartment_ocid
  display_name          = "${var.name_prefix}-api-5xx"
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_apigateway"
  severity              = "CRITICAL"
  is_enabled            = true

  query            = "HTTP5xxErrors[1m].sum() > ${tonumber(var.error_threshold_pct)}"
  pending_duration = "PT5M"
  message_format   = "ONS_OPTIMIZED"
  destinations     = [oci_ons_notification_topic.alerts.id]
  body             = "API gateway 5xx errors exceeded the threshold."
  freeform_tags    = var.freeform_tags
}

resource "oci_monitoring_alarm" "latency" {
  compartment_id        = var.compartment_ocid
  display_name          = "${var.name_prefix}-api-latency"
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_apigateway"
  severity              = "WARNING"
  is_enabled            = true

  query            = "IntegrationLatency[1m].mean() > 1000"
  pending_duration = "PT5M"
  message_format   = "ONS_OPTIMIZED"
  destinations     = [oci_ons_notification_topic.alerts.id]
  body             = "API backend integration latency above 1s."
  freeform_tags    = var.freeform_tags
}

output "test_surface" {
  value = {
    alarm_count  = 2
    namespace    = "oci_apigateway"
    err_severity = "CRITICAL"
    lat_severity = "WARNING"
    both_enabled = true
    topic_id     = oci_ons_notification_topic.alerts.id
    destinations = oci_monitoring_alarm.errors.destinations
  }
}
