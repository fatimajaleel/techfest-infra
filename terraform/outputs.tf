output "instance_public_ips" {
  description = "Public IP addresses of web servers"
  value       = aws_instance.web[*].public_ip
}

output "instance_ids" {
  description = "EC2 instance IDs"
  value       = aws_instance.web[*].id
}

output "load_balancer_dns" {
  description = "Public DNS address of load balancer"
  value       = aws_lb.techfest.dns_name
}

output "website_url" {
  description = "Tech Fest website URL"
  value       = "http://${aws_lb.techfest.dns_name}"
}

output "availability_zones" {
  description = "Availability zones used"
  value       = local.availability_zones
}