locals {
  homeauto_allow_base_policies = {
    lan_main_return = {
      name                        = "Allow established return from lan_main to homeauto"
      protocol                    = "all"
      connection_states           = ["ESTABLISHED", "RELATED"]
      source_zone_id              = local.homeauto_lan_main_zone_id
      source_network_ids          = [local.homeauto_network_ids.lan_main]
      destination_zone_id         = local.homeauto_zone_id
      destination_matching_target = "NETWORK"
      destination_network_ids     = [local.homeauto_network_ids.homeauto]
    }
    lan_main_bambuddy = {
      name                        = "Allow lan_main to homeauto Bambuddy"
      source_zone_id              = local.homeauto_lan_main_zone_id
      source_network_ids          = [local.homeauto_network_ids.lan_main]
      destination_zone_id         = local.homeauto_zone_id
      destination_matching_target = "NETWORK"
      destination_network_ids     = [local.homeauto_network_ids.homeauto]
      destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_bambuddy_tcp_ports"]
    }
    homeauto_esphome = {
      name                        = "Allow homeauto ESPHome to lan_main"
      destination_zone_id         = local.homeauto_lan_main_zone_id
      destination_matching_target = "NETWORK"
      destination_network_ids     = [local.homeauto_network_ids.lan_main]
      destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_esphome_tcp_ports"]
    }
    homeauto_ipp = {
      name                        = "Allow homeauto IPP printing to lan_main"
      destination_zone_id         = local.homeauto_lan_main_zone_id
      destination_matching_target = "NETWORK"
      destination_network_ids     = [local.homeauto_network_ids.lan_main]
      destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_ipp_tcp_ports"]
    }
    homeauto_management = {
      name                        = "Allow management Home Assistant UI to homeauto"
      source_zone_id              = local.homeauto_management_zone_id
      source_network_ids          = [local.homeauto_network_ids.management]
      destination_zone_id         = local.homeauto_zone_id
      destination_matching_target = "NETWORK"
      destination_network_ids     = [local.homeauto_network_ids.homeauto]
      destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_ha_tcp_ports"]
    }
    homeauto_dns_tcp = {
      name                      = "Allow homeauto DNS over TCP to WAN"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_dns_ports"]
    }
    homeauto_dns_udp = {
      name                      = "Allow homeauto DNS over UDP to WAN"
      protocol                  = "udp"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_dns_ports"]
    }
    homeauto_ntp = {
      name                      = "Allow homeauto NTP to WAN"
      protocol                  = "udp"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_ntp_ports"]
    }
    homeauto_https = {
      name                      = "Allow homeauto HTTPS to WAN"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_https_ports"]
    }
    homeauto_mqtt_tls = {
      name                      = "Allow homeauto MQTT over TLS to WAN"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_mqtt_tls_ports"]
    }
    homeauto_fcm = {
      name                      = "Allow homeauto push notifications to WAN"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_fcm_ports"]
    }
    homeauto_stun = {
      name                      = "Allow homeauto STUN/TURN to WAN"
      protocol                  = "udp"
      destination_port_group_id = local.homeauto_firewall_group_ids["homeauto_policy_stun_ports"]
    }
  }
}
