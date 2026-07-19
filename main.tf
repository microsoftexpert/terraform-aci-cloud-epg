# ── Keystone: the cloud EPG ──────────────────────────────────────────────────────
# aci_cloud_epg (class cloudEPg) is the classic (SDKv2) resource for a cloud
# endpoint group under the Cloud Network Controller; its id is the Distinguished
# Name uni/tn-{tenant}/cloudapp-{app}/cloudepg-{name}. `name` is immutable — a
# change forces a new cloud EPG. The parent Cloud Application container is
# referenced through cloud_applicationcontainer_dn — this resource's own
# required parent attribute; it has no generic parent_dn.
resource "aci_cloud_epg" "this" {
  cloud_applicationcontainer_dn = var.cloud_application_container_dn
  name                          = var.cloud_epg.name

  match_t        = var.cloud_epg.match_t
  flood_on_encap = var.cloud_epg.flood_on_encap ? "enabled" : "disabled"
  pref_gr_memb   = var.cloud_epg.pref_gr_memb ? "include" : "exclude"
  prio           = var.cloud_epg.prio
  exception_tag  = var.cloud_epg.exception_tag

  # Metadata tail. This classic resource carries only the singular `annotation`
  # marker — no annotations/tags key-value lists exist on its schema.
  annotation  = var.cloud_epg.annotation
  name_alias  = var.cloud_epg.name_alias
  description = var.cloud_epg.description

  # Classic flat relations (relation_fv_rs_* / relation_cloud_rs_*), each a
  # set/singleton of Distinguished Names of objects owned by other modules.
  # Left null when empty so the module never fights provider-computed state.
  relation_cloud_rs_cloud_epg_ctx = var.cloud_epg.relation_to_vrf_dn
  relation_fv_rs_cust_qos_pol     = var.cloud_epg.relation_to_custom_qos_policy_dn

  relation_fv_rs_prov = length(var.cloud_epg.relation_to_provided_contract_dns) > 0 ? (
    var.cloud_epg.relation_to_provided_contract_dns
  ) : null
  relation_fv_rs_cons = length(var.cloud_epg.relation_to_consumed_contract_dns) > 0 ? (
    var.cloud_epg.relation_to_consumed_contract_dns
  ) : null
  relation_fv_rs_cons_if = length(var.cloud_epg.relation_to_consumed_contract_interface_dns) > 0 ? (
    var.cloud_epg.relation_to_consumed_contract_interface_dns
  ) : null
  relation_fv_rs_intra_epg = length(var.cloud_epg.relation_to_intra_epg_contract_dns) > 0 ? (
    var.cloud_epg.relation_to_intra_epg_contract_dns
  ) : null
  relation_fv_rs_prot_by = length(var.cloud_epg.relation_to_taboo_contract_dns) > 0 ? (
    var.cloud_epg.relation_to_taboo_contract_dns
  ) : null
  relation_fv_rs_sec_inherited = length(var.cloud_epg.relation_to_contract_master_dns) > 0 ? (
    var.cloud_epg.relation_to_contract_master_dns
  ) : null
}

# ── Children: endpoint selectors ─────────────────────────────────────────────────
# One aci_cloud_endpoint_selector (cloudEPSelector) per entry, iterated with
# for_each over a map keyed by selector name so inserts/removals never churn the
# whole set. Each selector is created under the cloud EPG via cloud_epg_dn — this
# classic resource's own required parent attribute; it has no generic parent_dn.
resource "aci_cloud_endpoint_selector" "this" {
  for_each = var.endpoint_selectors

  cloud_epg_dn     = aci_cloud_epg.this.id
  name             = each.key
  match_expression = each.value.match_expression
  description      = each.value.description
  name_alias       = each.value.name_alias
  annotation       = each.value.annotation
}
