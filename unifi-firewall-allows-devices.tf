locals {
  homeauto_allow_device_policies = merge(
    contains(keys(local.deployment.network_names), "admin") ? {
      admin_ha = {
        name                        = "Allow admin Home Assistant UI to homeauto"
        source_zone_id              = local.homeauto_admin_zone_id
        source_network_ids          = [local.homeauto_network_ids.admin]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_ha_tcp_ports"]
      }
      admin_bambuddy = {
        name                        = "Allow admin to homeauto Bambuddy"
        source_zone_id              = local.homeauto_admin_zone_id
        source_network_ids          = [local.homeauto_network_ids.admin]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_bambuddy_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_apple_hubs") ? {
      homeauto_apple_tv = {
        name                        = "Allow homeauto Apple TV protocols to Apple hubs"
        destination_zone_id         = local.homeauto_lan_main_zone_id
        destination_matching_target = "IP"
        destination_ip_group_id     = local.homeauto_firewall_group_ids["homeauto_policy_apple_hubs"]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_apple_tv_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_apple_hubs") ? {
      homekit_hap = {
        name                        = "Allow HomeKit HAP from Apple hubs to homeauto"
        source_zone_id              = local.homeauto_lan_main_zone_id
        source_matching_target      = "IP"
        source_network_ids          = null
        source_ip_group_id          = local.homeauto_firewall_group_ids["homeauto_policy_apple_hubs"]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_hap_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_tplink_ports") ? {
      homeauto_tplink = {
        name                        = "Allow homeauto TP-Link ports to lan_main"
        protocol                    = "tcp_udp"
        destination_zone_id         = local.homeauto_lan_main_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.lan_main]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_tplink_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_bambu_tcp_ports") ? {
      homeauto_bambu = {
        name                        = "Allow homeauto Bambu printer LAN ports to lan_main"
        protocol                    = "tcp"
        destination_zone_id         = local.homeauto_lan_main_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.lan_main]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_bambu_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_camera_srtp_ports") && contains(keys(local.homeauto_firewall_groups), "homeauto_policy_apple_hubs") ? {
      homeauto_camera_srtp = {
        name                        = "Allow homeauto camera SRTP to Apple hubs"
        protocol                    = "udp"
        destination_zone_id         = local.homeauto_lan_main_zone_id
        destination_matching_target = "IP"
        destination_ip_group_id     = local.homeauto_firewall_group_ids["homeauto_policy_apple_hubs"]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_camera_srtp_ports"]
      }
    } : {},
  )
}
