

output "availability_zones" {
  value = data.aws_availability_zones.available.names
}
output "alb_dns_name" {
  value = aws_lb.app_alb.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.web_tg.arn
}

output "asg_name" {
  value = aws_autoscaling_group.web_asg.name
}