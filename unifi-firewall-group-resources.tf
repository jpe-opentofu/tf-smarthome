data "unifi_network" "homeauto" {
  for_each = local.deployment.network_names

  name = each.value
}

data "unifi_firewall_zone" "homeauto" {
  for_each = local.homeauto_known_zone_names

  name = each.key
}

resource "unifi_firewall_group" "homeauto" {
  for_each = local.homeauto_firewall_groups

  name    = each.value.name
  type    = each.value.type
  members = each.value.members
}

check "homeauto_firewall_required_groups" {
  assert {
    condition = !local.homeauto_firewall_enabled || alltrue([
      for key in [
        "homeauto_policy_reverse_proxy",
        "homeauto_policy_automation",
        "homeauto_policy_internal_dns",
      ] : contains(keys(local.homeauto_firewall_groups), key)
    ])
    error_message = "homeauto_firewall.enabled requires firewall groups homeauto_policy_reverse_proxy, homeauto_policy_automation, and homeauto_policy_internal_dns."
  }
}
