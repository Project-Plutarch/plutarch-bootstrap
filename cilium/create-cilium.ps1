$config = Resolve-Path "$PSScriptRoot/../../plutarch-config/bootstrap/talos-config" -ErrorAction Stop
$manifest = Join-Path $config cilium.yaml

helm repo add cilium https://helm.cilium.io/
helm repo update

helm template `
    cilium `
    cilium/cilium `
    --version 1.18.0 `
    --namespace kube-system `
    --set ipam.mode=kubernetes `
    --set kubeProxyReplacement=true `
    --set 'securityContext.capabilities.ciliumAgent={CHOWN,KILL,NET_ADMIN,NET_RAW,IPC_LOCK,SYS_ADMIN,SYS_RESOURCE,DAC_OVERRIDE,FOWNER,SETGID,SETUID}' `
    --set 'securityContext.capabilities.cleanCiliumState={NET_ADMIN,SYS_ADMIN,SYS_RESOURCE}' `
    --set cgroup.autoMount.enabled=false `
    --set cgroup.hostRoot=/sys/fs/cgroup `
    --set k8sServiceHost=localhost `
    --set k8sServicePort=7445 | Out-File -FilePath $manifest -Encoding utf8
if ($LASTEXITCODE -ne 0) { throw "Cilium rendering failed" }

kubectl apply -f $manifest --kubeconfig (Join-Path $config kubeconfig)
