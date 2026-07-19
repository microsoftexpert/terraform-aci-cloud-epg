variable "cloud_application_container_dn" {
  type        = string
  description = <<-EOT
    Distinguished Name (DN) of the parent Cloud Application container this cloud
    EPG is created under (e.g. module.cloud_application_container.id, DN format
    uni/tn-{tenant}/cloudapp-{name}). Wired to the keystone's
    cloud_applicationcontainer_dn — this classic resource has no generic
    parent_dn attribute; cloud_applicationcontainer_dn is its current (and only)
    parent attribute. Required — a cloud EPG cannot exist outside a Cloud
    Application container.
  EOT

  validation {
    condition     = can(regex("^uni/tn-[^/]+/cloudapp-[^/]+$", var.cloud_application_container_dn))
    error_message = "cloud_application_container_dn must be a Cloud Application container DN of the form uni/tn-{tenant}/cloudapp-{name}."
  }
}

variable "cloud_epg" {
  description = <<-EOT
    The cloud EPG to manage (resource aci_cloud_epg, class cloudEPg, DN
    uni/tn-{tenant}/cloudapp-{name}/cloudepg-{name}).

    A cloud EPG is the endpoint-group construct of the ACI Cloud Network
    Controller policy model — the unit cloud endpoints (VM instances, cloud
    service instances) are classified into for forwarding and contract
    enforcement, resolved against a Cloud Application container in a public
    cloud (AWS / Azure / GCP) VRF. This is a classic (SDKv2) resource: it
    carries only the singular `annotation` marker (no `annotations` / `tags`
    key-value lists) and its contract-style relations are flat sets of
    Distinguished Names rather than typed relation_to_* objects. The minimal
    call (only `name`) produces the safe object: the EPG stays out of the
    preferred group (`pref_gr_memb = false` renders "exclude", so a contract
    stays required for reachability), no encapsulation-scoped flooding is
    forced (`flood_on_encap = false` renders "disabled"), and no relation is
    forced.

    object({
      name           = string                             # REQUIRED. Cloud EPG name; immutable — a change forces replacement. 1-64 chars.
      match_t        = optional(string, "AtleastOne")      # Provider-label match criteria. One of: All | AtleastOne | AtmostOne | None.
      flood_on_encap = optional(bool, false)               # Scope L2 multicast/broadcast/link-local flooding to the encapsulation. false -> "disabled", true -> "enabled".
      pref_gr_memb   = optional(bool, false)               # Preferred-group membership. false -> "exclude" (a contract stays required), true -> "include".
      prio           = optional(string, "unspecified")     # QoS priority class. One of: unspecified | level1..level6.
      exception_tag  = optional(string, null)              # Numeric exception tag, "0"-"512". null leaves it unmanaged.
      annotation     = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias     = optional(string, null)              # Display alias shown in the APIC GUI.
      description    = optional(string, null)              # Free-form description.

      # Classic flat relations (relation_fv_rs_* / relation_cloud_rs_*) — this
      # resource predates the migrated typed relation_to_* shape, so these are
      # sets/singletons of Distinguished Names of objects owned by other modules.
      relation_to_vrf_dn                          = optional(string, null)     # relation_cloud_rs_cloud_epg_ctx — the VRF (fvCtx) providing this cloud EPG's L3 context, by DN.
      relation_to_custom_qos_policy_dn            = optional(string, null)     # relation_fv_rs_cust_qos_pol — a custom QoS policy, by DN.
      relation_to_provided_contract_dns           = optional(list(string), []) # relation_fv_rs_prov — provided contracts (vzBrCP), by DN.
      relation_to_consumed_contract_dns           = optional(list(string), []) # relation_fv_rs_cons — consumed contracts (vzBrCP), by DN.
      relation_to_consumed_contract_interface_dns = optional(list(string), []) # relation_fv_rs_cons_if — consumed contract interfaces (vzCPIf), by DN.
      relation_to_intra_epg_contract_dns          = optional(list(string), []) # relation_fv_rs_intra_epg — intra-EPG isolation contracts, by DN.
      relation_to_taboo_contract_dns              = optional(list(string), []) # relation_fv_rs_prot_by — taboo contracts (vzTaboo), by DN.
      relation_to_contract_master_dns             = optional(list(string), []) # relation_fv_rs_sec_inherited — EPGs used as contract masters (fvEPg), by DN.
    })
  EOT

  type = object({
    name           = string
    match_t        = optional(string, "AtleastOne")
    flood_on_encap = optional(bool, false)
    pref_gr_memb   = optional(bool, false)
    prio           = optional(string, "unspecified")
    exception_tag  = optional(string, null)
    annotation     = optional(string, "orchestrator:terraform")
    name_alias     = optional(string, null)
    description    = optional(string, null)

    relation_to_vrf_dn                          = optional(string, null)
    relation_to_custom_qos_policy_dn            = optional(string, null)
    relation_to_provided_contract_dns           = optional(list(string), [])
    relation_to_consumed_contract_dns           = optional(list(string), [])
    relation_to_consumed_contract_interface_dns = optional(list(string), [])
    relation_to_intra_epg_contract_dns          = optional(list(string), [])
    relation_to_taboo_contract_dns              = optional(list(string), [])
    relation_to_contract_master_dns             = optional(list(string), [])
  })

  validation {
    condition     = length(var.cloud_epg.name) >= 1 && length(var.cloud_epg.name) <= 64
    error_message = "cloud_epg.name must be 1-64 characters (the ACI managed-object name limit)."
  }
  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.cloud_epg.name))
    error_message = "cloud_epg.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }
  validation {
    condition     = contains(["All", "AtleastOne", "AtmostOne", "None"], var.cloud_epg.match_t)
    error_message = "cloud_epg.match_t must be one of: All, AtleastOne, AtmostOne, None."
  }
  validation {
    condition     = contains(["unspecified", "level1", "level2", "level3", "level4", "level5", "level6"], var.cloud_epg.prio)
    error_message = "cloud_epg.prio must be one of: unspecified, level1, level2, level3, level4, level5, level6."
  }
  validation {
    condition = var.cloud_epg.exception_tag == null || (
      can(tonumber(var.cloud_epg.exception_tag)) &&
      tonumber(var.cloud_epg.exception_tag) >= 0 &&
      tonumber(var.cloud_epg.exception_tag) <= 512
    )
    error_message = "cloud_epg.exception_tag must be null or a numeric string from \"0\" to \"512\"."
  }
}

variable "endpoint_selectors" {
  description = <<-EOT
    Endpoint selectors under this cloud EPG (resource
    aci_cloud_endpoint_selector, class cloudEPSelector), as a map keyed by the
    selector name. Each selector's match_expression is the criteria the Cloud
    Network Controller evaluates against discovered cloud endpoints (tags,
    names, subnets, regions) to classify them into this EPG. Empty (the
    default) creates no selector — with no selector defined, no cloud endpoint
    is ever classified into the EPG.

    map(object({
      match_expression = string                     # REQUIRED. Match expression, e.g. "custom:Name=='admin-ep2'" or "IP=='10.0.1.0/24'".
      description      = optional(string, null)      # Free-form description.
      name_alias       = optional(string, null)       # Display alias shown in the APIC GUI.
      annotation       = optional(string, "orchestrator:terraform") # ACI annotation marker.
    }))
  EOT

  type = map(object({
    match_expression = string
    description      = optional(string, null)
    name_alias       = optional(string, null)
    annotation       = optional(string, "orchestrator:terraform")
  }))
  default = {}

  validation {
    condition     = alltrue([for k, s in var.endpoint_selectors : length(s.match_expression) > 0])
    error_message = "Every endpoint_selectors[*].match_expression must be a non-empty match expression string."
  }
}
