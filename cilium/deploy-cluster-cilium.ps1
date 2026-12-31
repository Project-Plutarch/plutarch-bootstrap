# Installs Cilium on a module-built cluster. The management cluster uses deploy-cilium.ps1.
param(
    [Parameter(Mandatory)] [ValidateSet("dev", "production", "ai")] [string]$Environment,
    [Parameter(Mandatory)] [string]$ClusterName,
    [Parameter(Mandatory)] [ValidateRange(1, 255)] [int]$ClusterId,
    [switch]$Gateway # install the Gateway API definitions first
)

$config = Resolve-Path "$PSScriptRoot/../../plutarch-config/bootstrap/$Environment" -ErrorAction Stop
$kubeconfig = Join-Path $config kubeconfig
$manifest = Join-Path $config cilium-rendered.yaml

helm repo add cilium https://helm.cilium.io/
helm repo update cilium

helm template cilium cilium/cilium `
    --version 1.18.0 `
    --namespace kube-system `
    --set "cluster.name=$ClusterName" `
    --set "cluster.id=$ClusterId" `
    --set ipam.mode=kubernetes `
    --set l2announcements.enabled=true `
    --set k8sClientRateLimit.qps=30 `
    --set k8sClientRateLimit.burst=60 `
    --set kubeProxyReplacement=true `
    --set "gatewayAPI.enabled=$(([bool]$Gateway).ToString().ToLower())" `
    --set "gatewayAPI.enableAlpn=$(([bool]$Gateway).ToString().ToLower())" `
    --set-string "gatewayAPI.gatewayClass.create=$(([bool]$Gateway).ToString().ToLower())" `
    --set 'securityContext.capabilities.ciliumAgent={CHOWN,KILL,NET_ADMIN,NET_RAW,IPC_LOCK,SYS_ADMIN,SYS_RESOURCE,DAC_OVERRIDE,FOWNER,SETGID,SETUID}' `
    --set 'securityContext.capabilities.cleanCiliumState={NET_ADMIN,SYS_ADMIN,SYS_RESOURCE}' `
    --set cgroup.autoMount.enabled=false `
    --set cgroup.hostRoot=/sys/fs/cgroup `
    --set k8sServiceHost=localhost `
    --set k8sServicePort=7445 | Out-File -FilePath $manifest -Encoding utf8
if ($LASTEXITCODE -ne 0) { throw "Cilium rendering failed" }

# helm template makes new certificates on every render; keep the ones already in the cluster.
$existing = @(kubectl --kubeconfig $kubeconfig -n kube-system get secret cilium-ca hubble-server-certs -o name --ignore-not-found)
if ($LASTEXITCODE -ne 0) { throw "Cannot check existing Cilium certificates" }
if ($existing.Count -eq 1) { throw "Only one Cilium certificate Secret exists; reconcile before applying" }
if ($existing.Count -eq 2) {
    $documents = [IO.File]::ReadAllText($manifest) -split '(?m)^---\s*$' | Where-Object {
        -not ($_ -match '(?m)^kind: Secret\s*$' -and $_ -match '(?m)^  name: (cilium-ca|hubble-server-certs)\s*$')
    }
    [IO.File]::WriteAllText($manifest, ($documents -join "`n---`n"))
}
kubectl apply -f $manifest --kubeconfig $kubeconfig
if ($LASTEXITCODE -ne 0) { throw "Cilium apply failed" }
