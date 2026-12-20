locals {
  homeauto_allow_service_policies = merge(
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_reverse_proxy") ? {
      reverse_proxy_homeauto = {
        name                        = "Allow reverse proxy to homeauto Home Assistant"
        source_zone_id              = local.homeauto_internal_zone_id
        source_matching_target      = "IP"
        source_network_ids          = null
        source_ip_group_id          = local.homeauto_firewall_group_ids["homeauto_policy_reverse_proxy"]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_ha_tcp_ports"]
      }
      reverse_proxy_bambuddy = {
        name                        = "Allow reverse proxy to homeauto Bambuddy"
        source_zone_id              = local.homeauto_internal_zone_id
        source_matching_target      = "IP"
        source_network_ids          = null
        source_ip_group_id          = local.homeauto_firewall_group_ids["homeauto_policy_reverse_proxy"]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_bambuddy_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_automation") ? {
      automation_ssh_homeauto = {
        name                        = "Allow automation SSH to homeauto"
        source_zone_id              = local.homeauto_internal_zone_id
        source_matching_target      = "IP"
        source_network_ids          = null
        source_ip_group_id          = local.homeauto_firewall_group_ids["homeauto_policy_automation"]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_ssh_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_internal_dns") ? {
      homeauto_internal_dns_tcp = {
        name                        = "Allow homeauto DNS over TCP to internal DNS"
        destination_zone_id         = local.homeauto_internal_zone_id
        destination_matching_target = "IP"
        destination_ip_group_id     = local.homeauto_firewall_group_ids["homeauto_policy_internal_dns"]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_dns_ports"]
      }
      homeauto_internal_dns_udp = {
        name                        = "Allow homeauto DNS over UDP to internal DNS"
        protocol                    = "udp"
        destination_zone_id         = local.homeauto_internal_zone_id
        destination_matching_target = "IP"
        destination_ip_group_id     = local.homeauto_firewall_group_ids["homeauto_policy_internal_dns"]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_dns_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_monitoring") ? {
      monitoring_homeauto = {
        name                        = "Allow monitoring scrape to homeauto"
        source_zone_id              = local.homeauto_internal_zone_id
        source_matching_target      = "IP"
        source_network_ids          = null
        source_ip_group_id          = local.homeauto_firewall_group_ids["homeauto_policy_monitoring"]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_metrics_tcp_ports"]
      }
    } : {},
    contains(keys(local.homeauto_firewall_groups), "homeauto_policy_govee_lights") ? {
      homeauto_govee_lights = {
        name                        = "Allow homeauto Govee LAN API requests"
        protocol                    = "udp"
        destination_zone_id         = local.homeauto_lan_main_zone_id
        destination_matching_target = "IP"
        destination_ip_group_id     = local.homeauto_firewall_group_ids["homeauto_policy_govee_lights"]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_govee_device_udp_ports"]
      }
      govee_lights_homeauto = {
        name                        = "Allow Govee LAN API replies to homeauto"
        protocol                    = "udp"
        source_zone_id              = local.homeauto_lan_main_zone_id
        source_matching_target      = "IP"
        source_network_ids          = null
        source_ip_group_id          = local.homeauto_firewall_group_ids["homeauto_policy_govee_lights"]
        destination_zone_id         = local.homeauto_zone_id
        destination_matching_target = "NETWORK"
        destination_network_ids     = [local.homeauto_network_ids.homeauto]
        destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_govee_reply_udp_ports"]
      }
    } : {},
  )
}
