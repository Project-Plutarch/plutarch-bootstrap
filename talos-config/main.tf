resource "talos_machine_secrets" "this" {}

data "talos_machine_configuration" "controlplane" {
  cluster_name     = var.cluster_name
  cluster_endpoint = var.cluster_endpoint
  machine_type     = "controlplane"
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = "v1.13"
}

data "talos_machine_configuration" "worker" {
  cluster_name     = var.cluster_name
  cluster_endpoint = var.cluster_endpoint
  machine_type     = "worker"
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = "v1.13"
}

data "talos_client_configuration" "this" {
  cluster_name         = var.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = [for k, v in var.node_data.controlplanes : v.ip]
}

resource "talos_machine_configuration_apply" "controlplane" {
  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.controlplane.machine_configuration
  for_each                    = var.node_data.controlplanes
  node                        = each.value.ip
  config_patches = concat(local.control_plane_network_patches, var.control_plane_patches, [
    templatefile("${path.module}/templates/install-disk-and-hostname.yaml.tmpl", {
      hostname     = each.value.hostname == null ? format("%s-cp-%s", var.cluster_name, index(keys(var.node_data.controlplanes), each.key)) : each.value.hostname
      install_disk = each.value.install_disk
    }),
    file("${path.module}/files/control-plane-workload-scheduling.yaml"),
    file("${path.module}/files/disable-default-kubernetes-cni.yaml"),
    ], each.value.network == null ? [] : [
    templatefile("${path.module}/templates/static-network.yaml.tmpl", each.value.network),
    ], [
    file("${path.module}/files/kubelet-serving-certificates.yaml"),
    yamlencode({
      machine = {
        install = {
          image = data.talos_image_factory_urls.installer.urls.installer
        }
      }
    }),
    ], contains(var.talos_extensions, "siderolabs/lldpd") ? [
    file("${path.module}/files/lldpd-config.yaml"),
    ] : [], var.talos_vip == null ? [] : [
    templatefile("${path.module}/templates/talos-vip.yaml.tmpl", {
      vip_address   = var.talos_vip.address
      vip_interface = coalesce(each.value.vip_interface, var.talos_vip.interface)
    }),
  ])
}

resource "talos_machine_configuration_apply" "worker" {
  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.worker.machine_configuration
  for_each                    = var.node_data.workers
  node                        = each.key
  config_patches = concat(local.cluster_network_patches, [
    templatefile("${path.module}/templates/install-disk-and-hostname.yaml.tmpl", {
      hostname     = each.value.hostname == null ? format("%s-worker-%s", var.cluster_name, index(keys(var.node_data.workers), each.key)) : each.value.hostname
      install_disk = each.value.install_disk
    }),
    file("${path.module}/files/disable-default-kubernetes-cni.yaml"),
    ], each.value.network == null ? [] : [
    templatefile("${path.module}/templates/static-network.yaml.tmpl", each.value.network),
    ], [
    file("${path.module}/files/kubelet-serving-certificates.yaml"),
    yamlencode({
      machine = {
        install = {
          image = data.talos_image_factory_urls.installer.urls.installer
        }
      }
    }),
    ], contains(var.talos_extensions, "siderolabs/lldpd") ? [
    file("${path.module}/files/lldpd-config.yaml"),
  ] : [])
}

resource "talos_machine_bootstrap" "this" {
  depends_on = [talos_machine_configuration_apply.controlplane]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = [for k, v in var.node_data.controlplanes : v.ip][0]
}

resource "talos_cluster_kubeconfig" "this" {
  depends_on           = [talos_machine_bootstrap.this]
  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = [for k, v in var.node_data.controlplanes : v.ip][0]
}

resource "talos_image_factory_schematic" "installer" {
  schematic = templatefile("${path.module}/templates/installer-schematic.yaml.tmpl", {
    extensions = var.talos_extensions
  })
}

data "talos_image_factory_urls" "installer" {
  talos_version = "v1.14.8"
  schematic_id  = talos_image_factory_schematic.installer.id
  platform      = "metal"
  architecture  = "amd64"
}
