locals {
  homeauto_allow_defaults = {
    protocol                    = "tcp"
    action                      = "ALLOW"
    connection_state_type       = "CUSTOM"
    connection_states           = ["NEW"]
    source_zone_id              = local.homeauto_zone_id
    source_matching_target      = "NETWORK"
    source_network_ids          = [local.homeauto_network_ids.homeauto]
    source_ip_group_id          = null
    destination_zone_id         = data.unifi_firewall_zone.homeauto["External"].id
    destination_matching_target = "ANY"
    destination_network_ids     = null
    destination_ip_group_id     = null
    destination_port_group_id   = null
  }

  homeauto_allow_policies = {
    for k, v in merge(
      local.homeauto_allow_base_policies,
      local.homeauto_allow_device_policies,
      local.homeauto_allow_service_policies,
    ) : k => merge(local.homeauto_allow_defaults, v)
  }
}
