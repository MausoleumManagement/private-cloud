## Bootstrapping
In the future we would like to automate this as well, but for the start, this is how to get a cluster working:

Apply the manifests for the `feywild` workload cluster (ArgoCD handles that already), then get the kubeconfig for our freshly created cluster

```bash
clusterctl get kubeconfig --kubeconfig-context nekropolis --namespace cluster-api feywild
```

Install CNI
```bash
cilium --context feywild install --version 1.20.5
```

The nodes should then become ready
```bash
k --context feywild get node
NAME                          STATUS   ROLES           AGE   VERSION
feywild-control-plane-kjzpz   Ready    control-plane   28m   v1.35.9
feywild-control-plane-njzq8   Ready    control-plane   27m   v1.35.9
feywild-control-plane-r7rbn   Ready    control-plane   30m   v1.35.9
feywild-md-0-m64ts-7f94x      Ready    <none>          28m   v1.35.9
feywild-md-0-m64ts-g92dk      Ready    <none>          28m   v1.35.9
feywild-md-0-m64ts-qd66m      Ready    <none>          28m   v1.35.9
```
