# Optional network patches, applied to every node when the matching variable is set.
locals {
  cluster_network_patches = concat(
    var.pod_subnets == null ? [] : [yamlencode({ cluster = { network = { podSubnets = var.pod_subnets } } })],
    var.service_subnets == null ? [] : [yamlencode({ cluster = { network = { serviceSubnets = var.service_subnets } } })],
    var.node_subnets == null ? [] : [yamlencode({
      machine = { kubelet = { nodeIP = { validSubnets = var.node_subnets } } }
    })],
  )
  control_plane_network_patches = concat(
    local.cluster_network_patches,
    var.node_subnets == null ? [] : [yamlencode({ cluster = { etcd = { advertisedSubnets = var.node_subnets } } })],
  )
}
