$config = Resolve-Path "$PSScriptRoot/../../plutarch-config/bootstrap/talos-config" -ErrorAction Stop
$ciliumConfig = Join-Path $config "../cilium"
New-Item -ItemType Directory -Force -Path $ciliumConfig | Out-Null
$manifest = Join-Path $ciliumConfig cilium-rendered.yaml
$gatewayClassConfig = Join-Path $config "../../platform/cilium/gateway/gateway-class.yaml"
$gatewayClassCreate = if (Test-Path $gatewayClassConfig) { "false" } else { "true" }

helm repo add cilium https://helm.cilium.io/
helm repo update

helm template `
    cilium `
    cilium/cilium `
    --version 1.18.0 `
    --namespace kube-system `
    --set ipam.mode=kubernetes `
    --set l2announcements.enabled=true `
    --set k8sClientRateLimit.qps=30 `
    --set k8sClientRateLimit.burst=60 `
    --set updateStrategy.rollingUpdate.maxUnavailable=1 `
    --set gatewayAPI.enabled=true `
    --set-string "gatewayAPI.gatewayClass.create=$gatewayClassCreate" `
    --set kubeProxyReplacement=true `
    --set 'securityContext.capabilities.ciliumAgent={CHOWN,KILL,NET_ADMIN,NET_RAW,IPC_LOCK,SYS_ADMIN,SYS_RESOURCE,DAC_OVERRIDE,FOWNER,SETGID,SETUID}' `
    --set 'securityContext.capabilities.cleanCiliumState={NET_ADMIN,SYS_ADMIN,SYS_RESOURCE}' `
    --set cgroup.autoMount.enabled=false `
    --set cgroup.hostRoot=/sys/fs/cgroup `
    --set k8sServiceHost=localhost `
    --set k8sServicePort=7445 | Out-File -FilePath $manifest -Encoding utf8
if ($LASTEXITCODE -ne 0) { throw "Cilium rendering failed" }

# Helm template generates new certificates on every render. Keep both existing
# certificates together so a routine configuration update cannot rotate them.
$kubeconfig = Join-Path $config kubeconfig
$existingSecrets = @(kubectl --kubeconfig $kubeconfig -n kube-system get secret cilium-ca hubble-server-certs -o name --ignore-not-found)
if ($LASTEXITCODE -ne 0) { throw "Cannot check existing Cilium certificates" }
if ($existingSecrets.Count -eq 1) { throw "Only one Cilium certificate Secret exists; reconcile certificates before applying" }
if ($existingSecrets.Count -eq 2) {
    $documents = [IO.File]::ReadAllText($manifest) -split '(?m)^---\s*$'
    $documents = $documents | Where-Object {
        -not ($_ -match '(?m)^kind: Secret\s*$' -and $_ -match '(?m)^  name: (cilium-ca|hubble-server-certs)\s*$')
    }
    [IO.File]::WriteAllText($manifest, ($documents -join "`n---`n"))
}
kubectl apply -f $manifest --kubeconfig $kubeconfig
if ($LASTEXITCODE -ne 0) { throw "Cilium apply failed" }

# Keep environment-specific gateway service settings out of the public chart.
if (Test-Path $gatewayClassConfig) {
    kubectl apply -f $gatewayClassConfig --kubeconfig $kubeconfig
    if ($LASTEXITCODE -ne 0) { throw "GatewayClass configuration failed" }
}