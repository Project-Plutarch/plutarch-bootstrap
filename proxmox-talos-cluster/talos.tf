locals {
  controlplanes = { for name, n in var.nodes : name => n if n.role == "controlplane" }
  first_ip      = local.controlplanes[sort(keys(local.controlplanes))[0]].ip

  common_patches = [
    file("${path.module}/../talos-config/files/disable-default-kubernetes-cni.yaml"),
    file("${path.module}/../talos-config/files/kubelet-serving-certificates.yaml"),
    yamlencode({
      cluster = { network = { podSubnets = var.pod_subnets, serviceSubnets = var.service_subnets } }
      machine = {
        install = { disk = "/dev/sda", image = data.talos_image_factory_urls.this.urls.installer }
        kubelet = { nodeIP = { validSubnets = [var.network.cidr] } }
      }
    }),
  ]

  control_plane_patches = [
    yamlencode({
      cluster = {
        etcd                           = { advertisedSubnets = [var.network.cidr] }
        allowSchedulingOnControlPlanes = var.schedule_on_control_planes
      }
    }),
    templatefile("${path.module}/../talos-config/templates/talos-vip.yaml.tmpl", {
      vip_address   = var.vip
      vip_interface = var.vip_interface
    }),
  ]
}

resource "talos_machine_secrets" "this" {}

data "talos_machine_configuration" "this" {
  for_each = toset(["controlplane", "worker"])

  cluster_name     = var.cluster_name
  cluster_endpoint = "https://${var.vip}:6443"
  machine_type     = each.value
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = var.talos_config_contract
}

resource "talos_machine_configuration_apply" "node" {
  for_each   = var.nodes
  depends_on = [proxmox_virtual_environment_vm.node]

  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.this[each.value.role].machine_configuration
  node                        = each.value.ip
  config_patches = concat(
    local.common_patches,
    each.value.role == "controlplane" ? local.control_plane_patches : [],
    [yamlencode({ apiVersion = "v1alpha1", kind = "HostnameConfig", hostname = each.key, auto = "off" })],
  )
}

resource "talos_machine_bootstrap" "this" {
  depends_on = [talos_machine_configuration_apply.node]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = local.first_ip
}

resource "talos_cluster_kubeconfig" "this" {
  depends_on = [talos_machine_bootstrap.this]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = local.first_ip
}

data "talos_client_configuration" "this" {
  cluster_name         = var.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = [for n in values(local.controlplanes) : n.ip]
  nodes                = [for n in values(var.nodes) : n.ip]
}
