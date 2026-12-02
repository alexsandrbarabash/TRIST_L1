output "instance_id" {
  description = "ID of the created EC2 instance."
  value       = aws_instance.cloudflow.id
}

output "public_ip" {
  description = "Public IPv4 address of the EC2 instance."
  value       = aws_instance.cloudflow.public_ip
}

output "public_dns" {
  description = "Public DNS name of the EC2 instance."
  value       = aws_instance.cloudflow.public_dns
}

output "website_url" {
  description = "URL of the deployed CloudFlow website."
  value       = "http://${aws_instance.cloudflow.public_ip}"
}

output "ssh_command" {
  description = "Command for connecting to the instance over SSH."
  value       = "ssh -i ${trimsuffix(var.ssh_public_key_path, ".pub")} ubuntu@${aws_instance.cloudflow.public_ip}"
}
