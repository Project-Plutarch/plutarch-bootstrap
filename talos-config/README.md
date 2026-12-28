# Talos cluster bootstrap

When the LLDP extension is selected, Terraform supplies its required service
configuration. Without it, Talos waits for the extension during startup and
can eventually restart the node when the boot sequence times out. The supplied
configuration keeps the extension's default settings.

Keep plutarch-config beside plutarch-bootstrap. Run the commands below from
plutarch-bootstrap/talos-config. Terraform stores state in the sibling
plutarch-config/bootstrap/talos-config directory. For an existing cluster,
check that the state file is present before planning.

Place terraform.tfvars in that directory with cluster_name, cluster_endpoint,
node_data and talos_extensions. See variables.tf for the node fields and optional
talos_vip. For a new cluster, boot the machines into Talos maintenance mode.

Networking is optional. Without these settings nodes use DHCP and the Talos
default Pod and Service ranges.

- `network` on a node sets a fixed address: `interface`, `address` (CIDR),
  `gateway` and `nameservers`. `ip` must be the same address, without the prefix.
  Also reserve it on the DHCP server, so the node keeps it in maintenance mode.
- `pod_subnets` and `service_subnets` set the cluster ranges. Choose them before
  the cluster is created; do not change them on a running cluster.
- `node_subnets` selects which node address the kubelet and etcd use.

    terraform init
    terraform state list
    terraform plan -var-file=../../plutarch-config/bootstrap/talos-config/terraform.tfvars
    terraform apply -var-file=../../plutarch-config/bootstrap/talos-config/terraform.tfvars

Export the client configurations in PowerShell.

    $config = Resolve-Path ../../plutarch-config/bootstrap/talos-config
    terraform output -raw kubeconfig | Set-Content "$config/kubeconfig" -Encoding ascii
    terraform output -raw talosconfig | Set-Content "$config/talosconfig" -Encoding ascii

From talos-config, run the PowerShell script to render and apply Cilium.

    ../cilium/deploy-cilium.ps1

Helm can generate private keys in the rendered Cilium manifest. Keep it in
plutarch-config/bootstrap/cilium and follow the Cilium README for updates.
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_talos"></a> [talos](#requirement\_talos) | 0.12.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_talos"></a> [talos](#provider\_talos) | 0.12.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [talos_cluster_kubeconfig.this](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/resources/cluster_kubeconfig) | resource |
| [talos_machine_bootstrap.this](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/resources/machine_bootstrap) | resource |
| [talos_machine_configuration_apply.controlplane](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/resources/machine_configuration_apply) | resource |
| [talos_machine_configuration_apply.worker](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/resources/machine_configuration_apply) | resource |
| [talos_machine_secrets.this](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/resources/machine_secrets) | resource |
| [talos_client_configuration.this](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/data-sources/client_configuration) | data source |
| [talos_machine_configuration.controlplane](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/data-sources/machine_configuration) | data source |
| [talos_machine_configuration.worker](https://registry.terraform.io/providers/siderolabs/talos/0.12.0/docs/data-sources/machine_configuration) | data source |
