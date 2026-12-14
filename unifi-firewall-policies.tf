resource "terraform_data" "homeauto_allow_set" {
  input = sort(keys(local.homeauto_allow_policies))
}

resource "unifi_firewall_policy" "homeauto_allow" {
  for_each = local.homeauto_allow_policies

  name                  = each.value.name
  description           = "Allows least-privilege smart-home network flows."
  action                = each.value.action
  enabled               = local.homeauto_firewall_enabled
  logging               = true
  protocol              = each.value.protocol
  connection_state_type = each.value.connection_state_type
  connection_states     = try(each.value.connection_states, null)

  source = {
    zone_id            = each.value.source_zone_id
    matching_target    = each.value.source_matching_target
    network_ids        = try(each.value.source_network_ids, null)
    ip_group_id        = try(each.value.source_ip_group_id, null)
    port_matching_type = try(each.value.source_port_group_id, null) == null ? null : "OBJECT"
    port_group_id      = try(each.value.source_port_group_id, null)
  }

  destination = {
    zone_id            = each.value.destination_zone_id
    matching_target    = each.value.destination_matching_target
    network_ids        = try(each.value.destination_network_ids, null)
    ip_group_id        = try(each.value.destination_ip_group_id, null)
    port_matching_type = try(each.value.destination_port_group_id, null) == null ? null : "OBJECT"
    port_group_id      = try(each.value.destination_port_group_id, null)
  }
}

resource "unifi_firewall_policy" "homeauto_deny" {
  for_each = local.homeauto_deny_policies

  name        = each.value.name
  description = "Blocks unlisted smart-home network traffic."
  action      = "BLOCK"
  enabled = startswith(each.key, "lan-main-to-") ? (
    local.homeauto_lan_main_isolation_enabled
  ) : local.homeauto_firewall_enabled
  logging               = true
  protocol              = "all"
  connection_state_type = "CUSTOM"
  connection_states     = ["NEW"]

  source = {
    zone_id         = each.value.source_zone_id
    matching_target = "NETWORK"
    network_ids     = each.value.source_network_ids
  }

  destination = {
    zone_id         = each.value.destination_zone_id
    matching_target = each.value.destination_network_ids == null ? "ANY" : "NETWORK"
    network_ids     = each.value.destination_network_ids
  }

  lifecycle {
    replace_triggered_by = [terraform_data.homeauto_allow_set]
  }

  depends_on = [unifi_firewall_policy.homeauto_allow]
}
