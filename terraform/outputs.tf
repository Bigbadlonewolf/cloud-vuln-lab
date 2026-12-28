output "test_vm_ips" {
  description = "Internal addresses of the temporary test servers."
  value       = { for k, v in google_compute_instance.test : k => v.network_interface[0].network_ip }
}

output "target_ips" {
  description = "Internal addresses of the target servers."
  value       = { for k, v in google_compute_instance.target : k => v.network_interface[0].network_ip }
}
