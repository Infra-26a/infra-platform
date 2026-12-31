output "name_servers" {
  description = "Nameservers to configure in IONOS"
  value       = module.route53.name_servers
}

output "hosted_zone_id" {
  description = "Hosted zone ID for ExternalDNS and cert-manager"
  value       = module.route53.hosted_zone_id
}