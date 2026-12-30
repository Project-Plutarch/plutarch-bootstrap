# Talos clusters on Proxmox

A Terraform module that creates virtual machines on Proxmox, installs Talos and
bootstraps Kubernetes. It is used by the dev, production and AI cluster folders,
which sit beside this repository. Each has its own state.

The existing management cluster uses `../talos-config` and is not affected.

## Before applying

1. Create the cluster VLAN, its gateway and firewall rules on the router.
2. Allow the VLAN as tagged on the switch port of each Proxmox host.
3. Make the Proxmox bridge VLAN aware. Keep console access while changing it,
   because a mistake can cut off the host.
4. Check that the node addresses and virtual IP are free and outside the DHCP range.
5. Check that VM IDs are unused and that hosts have enough memory and storage.
6. Trust the Proxmox certificate authority on the computer running Terraform.
7. Set `PROXMOX_VE_API_TOKEN` to a token that can create VMs and download ISOs.

The computer running Terraform must reach the nodes on port 50000 and the
virtual IP on port 6443.

## Applying

Run the commands in the cluster folder's README. Start with the dev cluster.

Check the guest network interface name on the first build. The default is
`eth0`. If it differs, the virtual IP will not appear and bootstrap will wait.

    talosctl get links --insecure --nodes <node address>

## After applying

Nodes stay `NotReady` until Cilium is installed. Save the kubeconfig output to
`plutarch-config/bootstrap/<environment>/kubeconfig`, then run the script with a
unique name and ID:

    ../cilium/deploy-cluster-cilium.ps1 -Environment production -ClusterName prod -ClusterId 3

Kubelet serving certificate requests stay pending until approved, and `kubectl logs`
and `exec` fail until then. To approve them automatically, assess and apply the
approver in `plutarch-management/kubelet-serving-cert-approver/`.

## Limits

- GPU or physical workers are not created by this module.
- Changing Talos versions here does not upgrade a running cluster. Use
  `talosctl upgrade`.
- State contains cluster secrets. Keep it private and backed up.
