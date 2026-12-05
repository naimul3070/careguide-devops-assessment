output "log_group_name" {
  description = "CloudWatch application log group"
  value       = aws_cloudwatch_log_group.careguide.name
}

output "dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.careguide.dashboard_name
}

output "cpu_alarm_name" {
  description = "High CPU alarm name"
  value       = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}
