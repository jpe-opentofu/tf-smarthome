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
      {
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
      },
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
      contains(keys(local.deployment.network_names), "admin") && contains(keys(local.homeauto_firewall_groups), "homeauto_policy_bambu_tcp_ports") ? {
        admin_bambu = {
          name                        = "Allow admin to homeauto Bambu printer LAN ports"
          source_zone_id              = local.homeauto_admin_zone_id
          source_network_ids          = [local.homeauto_network_ids.admin]
          destination_zone_id         = local.homeauto_zone_id
          destination_matching_target = "NETWORK"
          destination_network_ids     = [local.homeauto_network_ids.homeauto]
          destination_port_group_id   = local.homeauto_firewall_group_ids["homeauto_policy_bambu_tcp_ports"]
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
    ) : k => merge(local.homeauto_allow_defaults, v)
  }
}
