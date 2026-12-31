# A new VM has an empty disk, so it boots the Talos ISO into maintenance mode.
# The cloud-init drive gives it its fixed address before Talos is installed.
resource "proxmox_virtual_environment_vm" "node" {
  for_each = var.nodes

  name            = each.key
  node_name       = each.value.proxmox_node
  vm_id           = each.value.vm_id
  tags            = [var.cluster_name, each.value.role]
  on_boot         = true
  stop_on_destroy = true
  scsi_hardware   = "virtio-scsi-single"
  boot_order      = ["scsi0", "ide2"]

  agent {
    enabled = contains(var.talos_extensions, "siderolabs/qemu-guest-agent")

    # The agent is not reachable until Talos is configured, so do not wait for it.
    wait_for_ip {
      ipv4 = false
      ipv6 = false
    }
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory_mb
  }

  disk {
    datastore_id = each.value.datastore
    interface    = "scsi0"
    size         = each.value.disk_gb
    file_format  = "raw"
    iothread     = true
    discard      = "on"
    ssd          = true
  }

  # Optional second disk for cluster storage such as Longhorn.
  dynamic "disk" {
    for_each = each.value.data_disk_gb == null ? [] : [each.value.data_disk_gb]

    content {
      datastore_id = each.value.datastore
      interface    = "scsi1"
      size         = disk.value
      file_format  = "raw"
      iothread     = true
      discard      = "on"
      ssd          = true
    }
  }

  cdrom {
    interface = "ide2"
    file_id   = proxmox_download_file.talos[each.value.proxmox_node].id
  }

  network_device {
    bridge  = var.network.bridge
    vlan_id = var.network.vlan_id
    model   = "virtio"
  }

  operating_system {
    type = "l26"
  }

  initialization {
    datastore_id = each.value.datastore
    interface    = "ide0" # ide2 holds the Talos ISO

    dns {
      servers = var.network.nameservers
    }

    ip_config {
      ipv4 {
        address = "${each.value.ip}/${split("/", var.network.cidr)[1]}"
        gateway = var.network.gateway
      }
    }
  }
}
