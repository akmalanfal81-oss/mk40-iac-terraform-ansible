output "vm_public_ip" {
  description = "Alamat IPv4 server target hasil provisi Terraform"
  value       = data.external.vm_ip.result.ip
}

output "ssh_connection_command" {
  value = "ssh -i ~/.ssh/mk40_iac_key ubuntu@${data.external.vm_ip.result.ip}"
}