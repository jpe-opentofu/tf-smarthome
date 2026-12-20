locals {
  homeauto_known_zone_names = toset([
    "Internal",
    "Management",
    "External",
    "Gateway",
  ])

  homeauto_internal_zone_names = setsubtract(
    local.homeauto_known_zone_names,
    toset(["External", "Gateway"]),
  )

  homeauto_firewall_enabled           = local.deployment.homeauto_firewall.enabled
  homeauto_lan_main_isolation_enabled = local.deployment.homeauto_firewall.lan_main_isolation_enabled

  homeauto_static_firewall_groups = {
    homeauto_policy_hap_tcp_ports = {
      name    = "homeauto_policy_hap_tcp_ports"
      type    = "port-group"
      members = toset(["21064-21093"])
    }
    homeauto_policy_esphome_tcp_ports = {
      name    = "homeauto_policy_esphome_tcp_ports"
      type    = "port-group"
      members = toset(["6053"])
    }
    homeauto_policy_ipp_tcp_ports = {
      name    = "homeauto_policy_ipp_tcp_ports"
      type    = "port-group"
      members = toset(["631"])
    }
    homeauto_policy_apple_tv_tcp_ports = {
      name    = "homeauto_policy_apple_tv_tcp_ports"
      type    = "port-group"
      members = toset(["7000", "49152-65535"])
    }
    homeauto_policy_dns_ports = {
      name    = "homeauto_policy_dns_ports"
      type    = "port-group"
      members = toset(["53"])
    }
    homeauto_policy_ntp_ports = {
      name    = "homeauto_policy_ntp_ports"
      type    = "port-group"
      members = toset(["123"])
    }
    homeauto_policy_https_ports = {
      name    = "homeauto_policy_https_ports"
      type    = "port-group"
      members = toset(["443"])
    }
    homeauto_policy_mqtt_tls_ports = {
      name    = "homeauto_policy_mqtt_tls_ports"
      type    = "port-group"
      members = toset(["8883"])
    }
    homeauto_policy_fcm_ports = {
      name    = "homeauto_policy_fcm_ports"
      type    = "port-group"
      members = toset(["5228-5230"])
    }
    homeauto_policy_stun_ports = {
      name    = "homeauto_policy_stun_ports"
      type    = "port-group"
      members = toset(["3478"])
    }
    homeauto_policy_ha_tcp_ports = {
      name    = "homeauto_policy_ha_tcp_ports"
      type    = "port-group"
      members = toset(["8123"])
    }
    homeauto_policy_bambuddy_tcp_ports = {
      name    = "homeauto_policy_bambuddy_tcp_ports"
      type    = "port-group"
      members = toset(["8000"])
    }
    homeauto_policy_ssh_tcp_ports = {
      name    = "homeauto_policy_ssh_tcp_ports"
      type    = "port-group"
      members = toset(["22"])
    }
    homeauto_policy_metrics_tcp_ports = {
      name    = "homeauto_policy_metrics_tcp_ports"
      type    = "port-group"
      members = toset(["8123"])
    }
    homeauto_policy_govee_device_udp_ports = {
      name    = "homeauto_policy_govee_device_udp_ports"
      type    = "port-group"
      members = toset(["4001", "4003"])
    }
    homeauto_policy_govee_reply_udp_ports = {
      name    = "homeauto_policy_govee_reply_udp_ports"
      type    = "port-group"
      members = toset(["4002"])
    }
  }

  homeauto_apple_hub_members = toset(local.deployment.homeauto_firewall.apple_hub_addresses)
  homeauto_tplink_ports      = toset(local.deployment.homeauto_firewall.tplink_ports)
  homeauto_bambu_tcp_ports   = toset(try(local.deployment.homeauto_firewall.bambu_tcp_ports, []))
  homeauto_camera_srtp_ports = toset(local.deployment.homeauto_firewall.homekit_camera_srtp_ports)

  homeauto_firewall_groups = merge(
    local.homeauto_static_firewall_groups,
    length(local.homeauto_apple_hub_members) == 0 ? {} : {
      homeauto_policy_apple_hubs = {
        name    = "homeauto_policy_apple_hubs"
        type    = "address-group"
        members = local.homeauto_apple_hub_members
      }
    },
    length(local.homeauto_tplink_ports) == 0 ? {} : {
      homeauto_policy_tplink_ports = {
        name    = "homeauto_policy_tplink_ports"
        type    = "port-group"
        members = local.homeauto_tplink_ports
      }
    },
    length(local.homeauto_bambu_tcp_ports) == 0 ? {} : {
      homeauto_policy_bambu_tcp_ports = {
        name    = "homeauto_policy_bambu_tcp_ports"
        type    = "port-group"
        members = local.homeauto_bambu_tcp_ports
      }
    },
    length(local.homeauto_camera_srtp_ports) == 0 ? {} : {
      homeauto_policy_camera_srtp_ports = {
        name    = "homeauto_policy_camera_srtp_ports"
        type    = "port-group"
        members = local.homeauto_camera_srtp_ports
      }
    },
    local.deployment.firewall_groups,
  )

  homeauto_network_ids = merge(
    {
      lan_main   = data.unifi_network.homeauto["lan_main"].id
      homeauto   = data.unifi_network.homeauto["homeauto"].id
      management = data.unifi_network.homeauto["management"].id
    },
    contains(keys(local.deployment.network_names), "admin") ? {
      admin = data.unifi_network.homeauto["admin"].id
    } : {},
  )

  homeauto_network_zone_names = {
    for network_key, network_id in local.homeauto_network_ids :
    network_key => one([
      for zone_name, zone in data.unifi_firewall_zone.homeauto :
      zone_name if contains(zone.network_ids, network_id)
    ])
  }

  homeauto_lan_main_zone_id = data.unifi_firewall_zone.homeauto[local.homeauto_network_zone_names.lan_main].id
  homeauto_zone_id          = data.unifi_firewall_zone.homeauto[local.homeauto_network_zone_names.homeauto].id
  homeauto_internal_zone_id = data.unifi_firewall_zone.homeauto["Internal"].id
  homeauto_management_zone_id = data.unifi_firewall_zone.homeauto[
    local.homeauto_network_zone_names.management
  ].id
  homeauto_admin_zone_id = contains(keys(local.deployment.network_names), "admin") ? data.unifi_firewall_zone.homeauto[
    local.homeauto_network_zone_names.admin
  ].id : null

  homeauto_firewall_group_ids = {
    for key in keys(local.homeauto_firewall_groups) :
    key => unifi_firewall_group.homeauto[key].id
  }
}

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
