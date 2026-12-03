output "topic_id" {
  value       = oci_ons_notification_topic.alerts.id
  description = "OCID of the alert notification topic."
}

output "error_alarm_id" {
  value       = oci_monitoring_alarm.errors.id
  description = "OCID of the 5xx alarm."
}
