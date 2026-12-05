For now, just invoke the generation script to get kubeconfig with a certificate that will be valide for 90 days by default


```
./user-credentials.sh

certificatesigningrequest.certificates.k8s.io/anubispaulista-1330168 approved
User "anubispaulista" set.
Cluster "nekropolis" set.
Context "default" created.
Switched to context "default".
./anubispaulista.kubeconfig.6i9JgT/anubispaulista.kubeconfig
ᛚᛖᛟᚾ  rbac [master] ⚡ 
ᛚᛖᛟᚾ  rbac [master] ⚡ ls -l anubispaulista.kubeconfig.6i9JgT
total 20
-rw------- 1 leon leon 1099 Dec  5 12:30 anubispaulista.crt
-rw-rw-r-- 1 leon leon  899 Dec  5 12:30 anubispaulista.csr
-rw------- 1 leon leon 1704 Dec  5 12:30 anubispaulista.key
-rw------- 1 leon leon 5509 Dec  5 12:30 anubispaulista.kubeconfig
```

