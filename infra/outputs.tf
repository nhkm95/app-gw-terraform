# Outputs
# output "jump_host_public_ip"   { value = module.vm_jump.public_ip }
# output "app_private_ip"        { value = module.vm_app.private_ip }
output "app_gateway_private_ip" { value = module.appgw.private_ip_address }
# output "jump_host_public_ip"   { value = module.vm_jump.public_ip }