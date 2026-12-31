variable "cluster_name" {
  description = "Talos cluster name, also used to name the VMs."
  type        = string
}

variable "vip" {
  description = "Kubernetes API virtual IP, shared by the control-plane nodes."
  type        = string
}

variable "vip_interface" {
  description = "Guest network interface that carries the virtual IP. Check with: talosctl get links --insecure --nodes <ip>"
  type        = string
  default     = "eth0"
}

variable "network" {
  description = "Node network shared by every VM in the cluster."
  type = object({
    cidr        = string
    gateway     = string
    nameservers = list(string)
    bridge      = string
    vlan_id     = number
  })
}

variable "pod_subnets" {
  description = "Pod CIDRs. Cannot be changed after the cluster is created."
  type        = list(string)
}

variable "service_subnets" {
  description = "Service CIDRs. Cannot be changed after the cluster is created."
  type        = list(string)
}

variable "nodes" {
  description = "VMs to create, keyed by node name."
  type = map(object({
    role         = string
    ip           = string
    vm_id        = number
    proxmox_node = string
    cores        = number
    memory_mb    = number
    disk_gb      = number
    datastore    = string
    data_disk_gb = optional(number)
  }))

  validation {
    condition     = alltrue([for n in values(var.nodes) : contains(["controlplane", "worker"], n.role)])
    error_message = "Each node role must be controlplane or worker."
  }

  validation {
    condition     = contains([1, 3, 5], length([for n in values(var.nodes) : n if n.role == "controlplane"]))
    error_message = "Use 1, 3 or 5 control-plane nodes."
  }

  validation {
    condition = (
      length(distinct([for n in values(var.nodes) : n.ip])) == length(var.nodes) &&
      length(distinct([for n in values(var.nodes) : n.vm_id])) == length(var.nodes)
    )
    error_message = "Node IP addresses and VM IDs must be unique."
  }
}

variable "iso_datastore" {
  description = "Proxmox datastore that holds ISO images."
  type        = string
  default     = "local"
}

variable "talos_version" {
  description = "Talos release to install."
  type        = string
  default     = "v1.14.8"
}

variable "talos_config_contract" {
  description = "Talos version used to generate machine configuration."
  type        = string
  default     = "v1.13"
}

variable "talos_extensions" {
  description = "Talos system extensions to include in the image."
  type        = list(string)
  default     = ["siderolabs/qemu-guest-agent"]
}

variable "schedule_on_control_planes" {
  description = "Allow ordinary workloads on control-plane nodes."
  type        = bool
  default     = false
}
