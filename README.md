# 💙 Cisco ACI **Cloud EPG** Terraform Module

> Manage a Cisco ACI **cloud EPG** and its **endpoint selectors** — the Cloud Network Controller's endpoint-group classification construct (class `cloudEPg`, DN `uni/tn-{tenant}/cloudapp-{app}/cloudepg-{name}`) and the criteria (class `cloudEPSelector`) that populate it — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-composite-8957E5)
![Resources](https://img.shields.io/badge/resources-2-2E7D32)

## 🧩 Overview

This module manages a Cisco Cloud Network Controller cloud EPG together with its endpoint selectors as one
coherent, secure-by-default unit:

- ☁️ **The cloud EPG** (`aci_cloud_epg.this`) — the cloud endpoint-group construct in the ACI Cloud Network
  Controller's Management Information Tree (MIT), addressed by the Distinguished Name
  `uni/tn-{tenant}/cloudapp-{app}/cloudepg-{name}`.
- 🎯 **Endpoint selectors** (`aci_cloud_endpoint_selector.this`, `for_each`) — the match-expression criteria
  that classify discovered cloud endpoints (VM instances, cloud service instances) into the EPG, keyed by
  selector name.
- 🛡️ **A secure posture by default** — the EPG stays out of the preferred group (a contract remains
  required for reachability) and no encapsulation-scoped flooding is forced.
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform`), `name_alias`, and
  `description`. This classic resource carries no `annotations` / `tags` key-value lists.
- 🔗 **Classic flat, DN-based relations** — a VRF context, a custom QoS policy, and provided / consumed /
  intra-EPG / taboo / contract-master relations, each a Distinguished Name (or set of DNs) rather than a
  migrated by-name `relation_to_*` object.
- 🔑 **Scope, not credentials** — the cloud EPG takes its parent Cloud Application container's DN
  (`cloud_application_container_dn`) as a required input; authentication and the controller URL are the
  caller's provider concern and are never module variables.

> 💡 **Why it matters:** the cloud EPG is where a Cloud Network Controller decides which discovered cloud
> endpoints share a security and forwarding posture. Its VRF relation ties it into the cloud tenant's
> routing context; its endpoint selectors are the only mechanism by which any endpoint ever joins the
> group. A secure, correctly-scoped cloud EPG — out of the preferred group by default, no relation forced —
> is the classification anchor every contract enforcement decision for cloud workloads depends on.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  tenant["terraform-aci-tenant"]:::sib
  cac["terraform-aci-cloud-application-container"]:::sib
  cepg["terraform-aci-cloud-epg (this module)"]:::this
  cloudepg["aci_cloud_epg - class cloudEPg - DN uni/tn-{t}/cloudapp-{a}/cloudepg-{n}"]:::keystone
  sel["aci_cloud_endpoint_selector - class cloudEPSelector (for_each)"]:::keystone
  vrf["terraform-aci-vrf"]:::sib
  ctxprofile["terraform-aci-cloud-context-profile"]:::sib
  ct["terraform-aci-contract"]:::sib
  qos["terraform-aci-qos"]:::sib

  tenant -->|"tenant_dn"| cac
  cac -->|"cloud_application_container_dn"| cepg
  cepg -->|"manages"| cloudepg
  cepg -->|"for_each endpoint_selectors"| sel
  vrf -->|"relation_to_vrf_dn (by DN)"| cepg
  ctxprofile -->|"scopes region/subnet reachability"| vrf
  ct -->|"relation_to_provided/consumed_contract_dns"| cepg
  qos -->|"relation_to_custom_qos_policy_dn"| cepg

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
```

The cloud EPG sits under the tenant's Cloud Application container (its parent, via
`cloud_application_container_dn`) and binds — by Distinguished Name — to a VRF, contracts, a custom QoS
policy, and any contract-master EPGs, each owned by its own module. It emits its `id` (the cloud EPG DN)
for anything authored from the consumer's side that needs to reference this EPG.

## 🧬 What this module builds

```mermaid
graph TD
  cacdn["cloud_application_container_dn (required)"]:::in
  cei["cloud_epg object (posture + classic flat relations)"]:::in
  sel["endpoint_selectors map (for_each)"]:::in
  this["aci_cloud_epg.this (keystone, cloudEPg)"]:::this
  sub["aci_cloud_endpoint_selector.this (for_each, cloudEPSelector)"]:::this
  oid["output: id (cloud EPG DN)"]:::out
  osel["output: endpoint_selector_dns (map)"]:::out

  cacdn --> this
  cei --> this
  this --> sub
  sel --> sub
  this --> oid
  sub --> osel

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_cloud_epg` | `this` | 1 (keystone) | The cloud EPG / cloud endpoint-group construct (`cloudEPg`). |
| `aci_cloud_endpoint_selector` | `this` | 0..N (`for_each` over `endpoint_selectors`) | Match-expression selectors that classify cloud endpoints into the EPG (`cloudEPSelector`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | Cloud Application container-scoped — requires a parent `cloud_application_container_dn`. Supported on a **Cisco Cloud Network Controller only** (AWS / Azure / GCP), not an on-premises APIC. |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`cloud_epg.name` is immutable.** Changing it forces replacement of the cloud EPG — and every
  endpoint selector under it. Treat renames as migrations.
- ⚠️ **The parent is wired through `cloud_applicationcontainer_dn`, and there is no generic `parent_dn`.**
  Both `aci_cloud_epg` and `aci_cloud_endpoint_selector` are classic (SDKv2) resources that predate the
  plugin-framework migration; each takes its own explicitly-named required parent attribute
  (`cloud_applicationcontainer_dn`, `cloud_epg_dn`) rather than a generic `parent_dn`.
- ℹ️ **Both resources in this module are classic (SDKv2), not migrated.** The keystone carries only the
  singular `annotation` marker — no `annotations` / `tags` key-value lists exist on its schema — and every
  contract-style relation is a flat `relation_fv_rs_*` / `relation_cloud_rs_*` attribute (a Distinguished
  Name, or a set of them) rather than the migrated typed, by-name `relation_to_*` shape seen on bridge
  domain, tenant, and application EPG.
- ⚠️ **`flood_on_encap` and `pref_gr_memb` are `"enabled"`/`"disabled"` and `"include"`/`"exclude"` strings
  under the hood.** This module surfaces both as `bool` and renders the string form in `main.tf`.
- ⚠️ **`exception_tag` is a numeric string, `"0"`-`"512"`.** The module validates the range at plan time
  while keeping the field a `string` to match the provider's own type; leave it `null` to manage nothing.
- ⚠️ **`validate_relation_dn` (provider default `true`)** fails the apply if `relation_to_vrf_dn`, any
  contract / contract-interface / taboo-contract / contract-master DN, or the custom QoS policy DN points
  at an object that does not yet exist — create the referenced object first, or in the same apply.
- ℹ️ **This construct exists on the Cloud Network Controller only.** `aci_cloud_epg` and
  `aci_cloud_endpoint_selector` are unsupported against an on-premises APIC fabric.

## 🔑 Required APIC Roles & Privileges

Scope the caller's login to the least privilege this module needs:

- **Create / modify the cloud EPG and its endpoint selectors:** the `tenant-admin` role (or a custom role
  with **cloud-tenant-networking** write privilege), scoped to the tenant's own security domain, on the
  Cloud Network Controller.
- **Referenced VRF, contracts, contract interfaces, taboo contract, contract-master EPGs, and custom QoS
  policy:** **read** privilege on each object named in the classic flat relation attributes.

The module never sees a credential — authentication is a provider/caller concern supplied out of band
(e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco Cloud Network Controller (`ACI_URL`) whose version is compatible with the `~> 2.20`
  provider, with the provider configured and authenticated by the caller. In production, set
  `insecure = false` with proper CA trust — the provider's own default (`insecure = true`) is not a safe
  steady state.
- This construct is supported on a **Cloud Network Controller only** — not an on-premises APIC fabric.
- The parent Cloud Application container (`cloud_application_container_dn`) already exists.
- If `relation_to_vrf_dn` is set, the referenced VRF exists (and a Cloud Context Profile scopes its
  reachability into the target cloud regions) so the provider's DN validation passes.
- Any contracts, contract interfaces, taboo contract, contract-master EPGs, or custom QoS policy referenced
  by the classic flat relations already exist.

## 📁 Module Structure

```
terraform-aci-cloud-epg/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # cloud_application_container_dn + cloud_epg object + endpoint_selectors map — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_cloud_epg.this (keystone) + aci_cloud_endpoint_selector.this (for_each children)
├── outputs.tf       # id (the cloud EPG DN) first, then name, endpoint_selector_dns
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://<cloud-network-controller>"; set insecure = false in production.
}

module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id # from terraform-aci-cloud-application-container
  cloud_epg                      = { name = "web-tier" }
}

output "cloud_epg_dn" {
  value = module.cloud_epg.id # pass this to anything binding to this cloud EPG by DN
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `cloud_application_container_dn` | string (DN) | terraform-aci-cloud-application-container |
| `cloud_epg` | `object({...})` | caller (name + posture + metadata tail + classic flat relations) |
| `endpoint_selectors` | `map(object({...}))` | caller |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Cloud EPG DN (`uni/tn-{tenant}/cloudapp-{app}/cloudepg-{name}`) — primary reference | downstream policy authored from the consumer's side, audits |
| `name` | Cloud EPG name | composition / audit |
| `endpoint_selector_dns` | Map of selector name → selector DN | audits / downstream reference |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a cloud EPG with secure defaults</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg                      = { name = "web-tier" }
}
```

> 💡 The minimal call creates only the cloud EPG. It stays out of the preferred group
> (`pref_gr_memb = false` renders `"exclude"`), so a contract remains required for reachability, and no
> relation or endpoint selector is created yet.
</details>

<details><summary><strong>2 · Description and GUI alias</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name        = "web-tier"
    name_alias  = "Web-Tier"
    description = "Web-tier cloud EPG — owned by the cloud platform team"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded
> in the DN.
</details>

<details><summary><strong>3 · Binding to a VRF context</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name               = "web-tier"
    relation_to_vrf_dn = module.vrf.id
  }
}
```

> ⚠️ `relation_to_vrf_dn` takes the VRF's Distinguished Name — not its name — because this is a classic
> flat relation. The referenced VRF must exist (or be created in the same apply) so the provider's DN
> validation passes.
</details>

<details><summary><strong>4 · A single endpoint selector by cloud tag</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg                      = { name = "web-tier", relation_to_vrf_dn = module.vrf.id }

  endpoint_selectors = {
    "match-web-tag" = { match_expression = "custom:Name=='web-tier'" }
  }
}
```

> 💡 `endpoint_selectors` is a map keyed by a stable natural key — the selector name — so adding a second
> selector later never disturbs this one's address in state.
</details>

<details><summary><strong>5 · Multiple selectors (union membership)</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg                      = { name = "web-tier", relation_to_vrf_dn = module.vrf.id }

  endpoint_selectors = {
    "match-web-tag"  = { match_expression = "custom:Name=='web-tier'" }
    "match-web-cidr" = { match_expression = "IP=='10.20.1.0/24'" }
  }
}
```

> ℹ️ Each map entry becomes its own `aci_cloud_endpoint_selector` resource under the EPG via `for_each` — a
> cloud endpoint matching **any** selector (the selectors are additive) joins the EPG.
</details>

<details><summary><strong>6 · A selector with description and GUI alias</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg                      = { name = "web-tier" }

  endpoint_selectors = {
    "match-web-tag" = {
      match_expression = "custom:Name=='web-tier'"
      description      = "Selects EC2/VM instances tagged Name=web-tier"
      name_alias        = "Web-Tag-Selector"
    }
  }
}
```

</details>

<details><summary><strong>7 · Binding provided and consumed contracts</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name                               = "web-tier"
    relation_to_vrf_dn                 = module.vrf.id
    relation_to_provided_contract_dns  = [module.contract_web.id]
    relation_to_consumed_contract_dns  = [module.contract_egress.id]
  }
}
```

> ⚠️ Every entry in `relation_to_provided_contract_dns` / `relation_to_consumed_contract_dns` must
> reference a contract that already exists — the provider's `validate_relation_dn` check fails the apply
> otherwise.
</details>

<details><summary><strong>8 · Binding a consumed contract interface</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name                                          = "web-tier"
    relation_to_vrf_dn                            = module.vrf.id
    relation_to_consumed_contract_interface_dns   = [module.imported_contract.id]
  }
}
```

> ℹ️ `relation_to_consumed_contract_interface_dns` binds an imported contract interface (`vzCPIf`) by DN —
> use it to consume a contract exported from another tenant.
</details>

<details><summary><strong>9 · Intra-EPG isolation contract</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name                                = "web-tier"
    relation_to_vrf_dn                  = module.vrf.id
    relation_to_intra_epg_contract_dns = [module.contract_intra_isolate.id]
  }
}
```

> 🔒 An intra-EPG contract enforces policy **between endpoints within this EPG** rather than at its
> boundary — a deliberate tightening beyond the default (no intra-EPG contract, endpoints communicate
> freely within the group). Use it to segment east-west traffic among instances in the same tier.
</details>

<details><summary><strong>10 · A taboo (deny) contract and a custom QoS policy</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name                             = "web-tier"
    relation_to_vrf_dn               = module.vrf.id
    relation_to_taboo_contract_dns   = [module.taboo_contract.id]
    relation_to_custom_qos_policy_dn = module.qos_policy.id
  }
}
```

> ℹ️ `relation_to_taboo_contract_dns` binds an explicit-deny (`vzTaboo`) contract;
> `relation_to_custom_qos_policy_dn` overrides the tenant's default QoS class for traffic sourced from this
> EPG.
</details>

<details><summary><strong>11 · Preferred-group membership (explicit opt-in)</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name         = "shared-services"
    pref_gr_memb = true
  }
}
```

> ⚠️ `pref_gr_memb = true` renders `"include"`, placing the EPG in the VRF's preferred group — endpoints in
> preferred-group EPGs communicate **without** a contract. This widens reachability versus the default
> (`"exclude"`); use it only for a deliberately open shared-services tier.
</details>

<details><summary><strong>12 · QoS priority and encapsulation-scoped flooding</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name           = "voice-tier"
    prio           = "level1"
    flood_on_encap = true
  }
}
```

> ℹ️ `prio` sets the QoS priority class for traffic sourced from this EPG; `flood_on_encap = true` renders
> `"enabled"`, scoping L2 multicast/broadcast/link-local flooding to the EPG's own encapsulation.
</details>

<details><summary><strong>13 · A fully-specified cloud EPG (metadata + relations + selectors combined)</strong></summary>

```hcl
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name                              = "web-tier"
    name_alias                        = "Web-Tier"
    description                       = "Web-tier cloud EPG"
    relation_to_vrf_dn                = module.vrf.id
    relation_to_provided_contract_dns = [module.contract_web.id]
    relation_to_consumed_contract_dns = [module.contract_egress.id]
    relation_to_custom_qos_policy_dn  = module.qos_policy.id
  }

  endpoint_selectors = {
    "match-web-tag" = {
      match_expression = "custom:Name=='web-tier'"
      description      = "Selects EC2/VM instances tagged Name=web-tier"
    }
  }
}
```

</details>

<details><summary><strong>14 · Many cloud EPGs from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  cloud_epgs = {
    "web-tier" = { name = "web-tier", relation_to_vrf_dn = module.vrf.id }
    "app-tier" = { name = "app-tier", relation_to_vrf_dn = module.vrf.id }
  }
}

module "cloud_epgs" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"
  for_each = local.cloud_epgs

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg                      = each.value
}

output "cloud_epg_dns" {
  value = { for k, m in module.cloud_epgs : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` at the caller level to manage a fleet of cloud EPGs from a
> single, auditable map.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — tenant → cloud application container → cloud EPG → endpoint selector</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The tenant — the root everything nests under.
module "tenant" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-tenant.git?ref=v1.0.0"
  tenant = { name = "cloud-prod", description = "Cloud production tenant" }
}

# 2) A VRF in the tenant — the L3 context this cloud EPG's endpoints route within.
module "vrf" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vrf.git?ref=v1.0.0"
  tenant_dn = module.tenant.id
  vrf       = { name = "cloud-vrf" }
}

# 3) A Cloud Application container in the tenant — the cloud EPG's direct parent.
module "cloud_application_container" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn = module.tenant.id
  name      = "web-app"
}

# 4) A contract the EPG will provide.
module "contract" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-contract.git?ref=v1.0.0"
  tenant_dn = module.tenant.id
  contract  = { name = "web-to-internet" }
}

# 5) This module: the cloud EPG, bound to the VRF and the contract, with an endpoint selector.
module "cloud_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_application_container.id
  cloud_epg = {
    name                               = "web-tier"
    relation_to_vrf_dn                 = module.vrf.id
    relation_to_provided_contract_dns  = [module.contract.id]
  }

  endpoint_selectors = {
    "match-web-tag" = { match_expression = "custom:Name=='web-tier'" }
  }
}

output "cloud_epg_dn" { value = module.cloud_epg.id }
```

> 🏗️ One tenant, one VRF, and one Cloud Application container in; a classified, contract-provided cloud
> EPG out — the endpoint selector is the only mechanism by which a discovered cloud endpoint ever joins
> it. This module is the classification anchor between the cloud tenant's routing context and every
> contract-enforcement decision made for its workloads.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `cloud_application_container_dn` | `string` | ✅ | — | Parent Cloud Application container DN (`uni/tn-{tenant}/cloudapp-{name}`); wired to the keystone's `cloud_applicationcontainer_dn`. |
| `cloud_epg` | `object({...})` | ✅ | — | The cloud EPG: name, posture, metadata tail, and classic flat DN-based relations. |
| `endpoint_selectors` | `map(object({...}))` | ➖ | `{}` | Endpoint selectors under the cloud EPG, keyed by selector name. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "cloud_application_container_dn" {
  type = string
  # validation: must match ^uni/tn-[^/]+/cloudapp-[^/]+$ (a Cloud Application container DN)
}

variable "cloud_epg" {
  type = object({
    name           = string                             # REQUIRED, immutable (force-new), 1-64 chars
    match_t        = optional(string, "AtleastOne")      # All | AtleastOne | AtmostOne | None
    flood_on_encap = optional(bool, false)               # false -> "disabled", true -> "enabled"
    pref_gr_memb   = optional(bool, false)               # false -> "exclude" (contract required), true -> "include"
    prio           = optional(string, "unspecified")     # unspecified | level1..level6
    exception_tag  = optional(string, null)              # numeric string "0"-"512"; null leaves unmanaged
    annotation     = optional(string, "orchestrator:terraform") # ACI annotation marker
    name_alias     = optional(string, null)              # GUI display alias
    description    = optional(string, null)              # free-form description

    # Classic flat relations — Distinguished Names of objects owned by other modules.
    relation_to_vrf_dn                          = optional(string, null)     # relation_cloud_rs_cloud_epg_ctx (fvCtx), by DN
    relation_to_custom_qos_policy_dn            = optional(string, null)     # relation_fv_rs_cust_qos_pol (qosCustomPol), by DN
    relation_to_provided_contract_dns           = optional(list(string), []) # relation_fv_rs_prov (vzBrCP), by DN
    relation_to_consumed_contract_dns           = optional(list(string), []) # relation_fv_rs_cons (vzBrCP), by DN
    relation_to_consumed_contract_interface_dns = optional(list(string), []) # relation_fv_rs_cons_if (vzCPIf), by DN
    relation_to_intra_epg_contract_dns          = optional(list(string), []) # relation_fv_rs_intra_epg (vzBrCP), by DN
    relation_to_taboo_contract_dns              = optional(list(string), []) # relation_fv_rs_prot_by (vzTaboo), by DN
    relation_to_contract_master_dns             = optional(list(string), []) # relation_fv_rs_sec_inherited (fvEPg), by DN
  })
  # validations: name length/charset; match_t / prio enums; exception_tag numeric range
}

variable "endpoint_selectors" {
  type = map(object({
    match_expression = string                     # REQUIRED. e.g. "custom:Name=='admin-ep2'"
    description      = optional(string, null)
    name_alias       = optional(string, null)
    annotation       = optional(string, "orchestrator:terraform")
  }))
  default = {}
  # validation: match_expression must be non-empty
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Cloud EPG Distinguished Name (`uni/tn-{tenant}/cloudapp-{app}/cloudepg-{name}`) | Primary cross-module reference. |
| `name` | Cloud EPG name | For composition / audit. |
| `endpoint_selector_dns` | Map of selector name → selector DN | For downstream reference / audit. |

## 🧠 Architecture Notes

- **Two resources, one keystone.** `aci_cloud_epg.this` is the keystone; `aci_cloud_endpoint_selector.this`
  is iterated with `for_each` over the `endpoint_selectors` map because a selector is meaningless without
  its cloud EPG and belongs in this module rather than a separate one.
- **Both resources classic (SDKv2), neither migrated.** There is no generic `parent_dn` on either resource
  — each takes its own explicitly-named required parent attribute (`cloud_applicationcontainer_dn`,
  `cloud_epg_dn`). Contract-style relations on the keystone are flat `relation_fv_rs_*` /
  `relation_cloud_rs_*` attributes carrying Distinguished Names, not the migrated by-name `relation_to_*`
  objects used on bridge domain / tenant / application EPG.
- **Module-level naming stays consistent; wiring stays faithful to the live schema.** The module exposes
  `relation_to_vrf_dn`, `relation_to_provided_contract_dns`, etc. as ergonomic, library-consistent input
  names, then wires each directly to its real flat provider attribute in `main.tf` — no synthesized
  by-name relation is invented where the live schema only supports DNs.
- **Boolean ergonomics.** `flood_on_encap` and `pref_gr_memb` are surfaced as Terraform `bool` and rendered
  to the provider's `"enabled"`/`"disabled"` and `"include"`/`"exclude"` strings in `main.tf`.
- **Stable `for_each` keys.** `endpoint_selectors` is keyed by selector name, so inserting or removing one
  selector never disturbs another's address in state, unlike a `count`-indexed list.
- **Null-when-empty for relation sets.** Every list-shaped relation is passed as `null` (not an empty list)
  when the caller supplies none, so the module never fights provider-computed state or produces a spurious
  diff.
- **Secure by default.** The minimal call keeps the EPG out of the preferred group (`pref_gr_memb` defaults
  to `false` / `"exclude"`, so a contract stays required for reachability) and forces no relation and no
  endpoint selector — nothing is classified into the EPG until explicitly opted in.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `cloud_epg.pref_gr_memb` | `false` (`"exclude"`) — a contract stays required for reachability | Set `true` for a deliberately open shared-services EPG. |
| `cloud_epg.flood_on_encap` | `false` (`"disabled"`) — no encapsulation-scoped flooding forced | Set `true` where per-encapsulation flooding scope is intentional. |
| `endpoint_selectors` | `{}` — no selector, so no endpoint is ever classified into the EPG | Add selectors explicitly once the EPG's contracts and VRF binding are in place. |
| `cloud_epg.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker; do not blank it. |
| Relation DNs (VRF, contracts, QoS policy, contract masters) | `null` / `[]` — no relation forced | Set explicitly, by DN, to bind a VRF, contract(s), QoS policy, or contract-master EPGs. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the cloud EPG carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against
  a sub-production Cloud Network Controller from their own pipeline, with a login scoped to the
  permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `cloud_epg` and `endpoint_selectors` object
  types, runs the name/enum/numeric-range validations, and confirms every argument exists in the provider
  schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against a Cloud Network Controller covers
  these): DN validation of the VRF / contract / QoS-policy / contract-master relations (server-side
  `validate_relation_dn`), controller-side name-collision checks, actual cloud-endpoint discovery and
  match-expression evaluation, and the computed DNs returned as `id` / `endpoint_selector_dns`.

## 💬 Example Output

```text
$ terraform output
id                     = "uni/tn-cloud-prod/cloudapp-web-app/cloudepg-web-tier"
name                   = "web-tier"
endpoint_selector_dns  = {
  "match-web-tag" = "uni/tn-cloud-prod/cloudapp-web-app/cloudepg-web-tier/epselector-match-web-tag"
}
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `cloud_epg.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `cloud_epg.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| Changing `cloud_epg.name` wants to destroy/recreate the EPG | `name` is immutable (force-new) | Treat a rename as a migration; expect the EPG and its selectors to be replaced. |
| `... must be one of: All, AtleastOne, AtmostOne, None` (or similar enum error) | `match_t` or `prio` is outside its closed enum | Use one of the documented values for that field. |
| `cloud_epg.exception_tag must be null or a numeric string from "0" to "512"` | `exception_tag` is out of range or non-numeric | Use a numeric string in range, or leave it `null`. |
| Apply fails validating a relation DN (VRF / contract / QoS policy / contract master) | The referenced object does not exist yet | Create the referenced object first (or in the same apply); do not disable `validate_relation_dn`. |
| No cloud endpoints ever join the EPG | `endpoint_selectors` is empty | Add at least one selector with a `match_expression` matching your discovered cloud endpoints. |
| Endpoints in this EPG communicate without a contract | `pref_gr_memb = true` (preferred-group membership) | Set `pref_gr_memb = false` (the default) unless an open shared-services posture is intentional. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_cloud_epg`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/cloud_epg)
- Cisco ACI provider — [`aci_cloud_endpoint_selector`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/cloud_endpoint_selector)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco ACI Cloud Network Controller object model — classes `cloudEPg` (cloud EPG) and `cloudEPSelector`
  (endpoint selector).
- Sibling modules: `terraform-aci-tenant`, `terraform-aci-cloud-application-container`, `terraform-aci-vrf`,
  `terraform-aci-cloud-context-profile`, `terraform-aci-contract`, `terraform-aci-qos`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
