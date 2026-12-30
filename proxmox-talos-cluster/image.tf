resource "talos_image_factory_schematic" "this" {
  schematic = yamlencode({
    customization = {
      systemExtensions = { officialExtensions = var.talos_extensions }
    }
  })
}

data "talos_image_factory_urls" "this" {
  talos_version = var.talos_version
  schematic_id  = talos_image_factory_schematic.this.id
  platform      = "nocloud"
  architecture  = "amd64"
}

# One copy per Proxmox host that runs a node of this cluster.
resource "proxmox_download_file" "talos" {
  for_each = toset([for n in values(var.nodes) : n.proxmox_node])

  node_name    = each.value
  datastore_id = var.iso_datastore
  content_type = "iso"
  url          = data.talos_image_factory_urls.this.urls.iso
  file_name    = "${var.cluster_name}-talos-${var.talos_version}.iso"
}
