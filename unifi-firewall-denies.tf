locals {
  homeauto_deny_defaults = {
    source_zone_id     = local.homeauto_zone_id
    source_network_ids = [local.homeauto_network_ids.homeauto]
  }

  homeauto_deny_policies = {
    for k, v in merge(
      {
        for zone_name in local.homeauto_internal_zone_names :
        "${replace(lower(zone_name), " ", "-")}-to-homeauto" => {
          name                    = "Deny ${zone_name} to homeauto"
          source_zone_id          = data.unifi_firewall_zone.homeauto[zone_name].id
          source_network_ids      = [for id in data.unifi_firewall_zone.homeauto[zone_name].network_ids : id if id != local.homeauto_network_ids.homeauto]
          destination_zone_id     = local.homeauto_zone_id
          destination_network_ids = [local.homeauto_network_ids.homeauto]
        }
        if length([
          for id in data.unifi_firewall_zone.homeauto[zone_name].network_ids :
          id if id != local.homeauto_network_ids.homeauto
        ]) > 0
      },
      {
        for zone_name in local.homeauto_internal_zone_names :
        "lan-main-to-${replace(lower(zone_name), " ", "-")}" => {
          name                    = "Deny lan_main to ${zone_name}"
          source_zone_id          = local.homeauto_lan_main_zone_id
          source_network_ids      = [local.homeauto_network_ids.lan_main]
          destination_zone_id     = data.unifi_firewall_zone.homeauto[zone_name].id
          destination_network_ids = [for id in data.unifi_firewall_zone.homeauto[zone_name].network_ids : id if id != local.homeauto_network_ids.lan_main]
        }
        if length([
          for id in data.unifi_firewall_zone.homeauto[zone_name].network_ids :
          id if id != local.homeauto_network_ids.lan_main
        ]) > 0
      },
      {
        homeauto_to_lan_main = {
          name                    = "Deny other homeauto traffic to lan_main"
          destination_zone_id     = local.homeauto_lan_main_zone_id
          destination_network_ids = [local.homeauto_network_ids.lan_main]
        }
        homeauto_to_wan = {
          name                    = "Deny other homeauto traffic to WAN"
          destination_zone_id     = data.unifi_firewall_zone.homeauto["External"].id
          destination_network_ids = null
        }
      },
    ) : k => merge(local.homeauto_deny_defaults, v)
  }
}
