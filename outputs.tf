output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the cloud EPG —
    uni/tn-{tenant}/cloudapp-{app}/cloudepg-{name}. This is the primary
    cross-module reference: pass it as cloud_epg_dn to any module that binds to
    this cloud EPG (e.g. a cloud-service-endpoint binding or a contract
    consumption authored from the consumer's side).
  EOT
  value       = aci_cloud_epg.this.id
}

output "name" {
  description = "The cloud EPG name (cloudEPg.name)."
  value       = aci_cloud_epg.this.name
}

output "endpoint_selector_dns" {
  description = "Map of selector name => selector DN (cloudEPSelector) for every managed endpoint selector."
  value       = { for k, s in aci_cloud_endpoint_selector.this : k => s.id }
}
