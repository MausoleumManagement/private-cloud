#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<EOF
Usage: $0 [--name USER] [--ttl DAYS] [--out-dir DIR]

Generates a private key, submits a CSR to the cluster for client-cert auth,
fetches the signed cert, and writes a self-contained kubeconfig. Output goes
into a freshly-created subdirectory of --out-dir (default: cwd).

Defaults: --name anubispaulista, --ttl 90, --out-dir . .
EOF
    exit "${1:-0}"
}

NAME="anubispaulista"
TTL=90
OUT_DIR="."

while [ $# -gt 0 ]; do
    case "$1" in
        --name)    NAME="$2"; shift 2 ;;
        --ttl)     TTL="$2"; shift 2 ;;
        --out-dir) OUT_DIR="$2"; shift 2 ;;
        -h|--help) usage 0 ;;
        *) echo "unknown arg: $1" >&2; usage 1 ;;
    esac
done

OUT="$(mktemp -d "$OUT_DIR/$NAME.kubeconfig.XXXXXX")"
trap 'rm -rf "$OUT"' EXIT
chmod 700 "$OUT"

openssl genrsa -out "$OUT/$NAME.key" 2048
chmod 600 "$OUT/$NAME.key"
openssl req -new -key "$OUT/$NAME.key" -out "$OUT/$NAME.csr" -subj "/CN=$NAME"

CSR_NAME="${NAME}-$$"
REQ_B64="$(base64 -w0 < "$OUT/$NAME.csr")"
cat <<EOF | kubectl create -f - >/dev/null
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $CSR_NAME
spec:
  request: $REQ_B64
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: $((TTL * 86400))
  usages:
  - client auth
EOF
kubectl certificate approve "$CSR_NAME"
kubectl get csr "$CSR_NAME" -o jsonpath='{.status.certificate}' | base64 -d > "$OUT/$NAME.crt"
chmod 600 "$OUT/$NAME.crt"

APISERVER="$(kubectl config view --minify --output 'jsonpath={.clusters[0].cluster.server}')"
CA_FILE="$OUT/.ca.crt"
kubectl config view --minify --flatten \
    --output 'jsonpath={.clusters[0].cluster.certificate-authority-data}' \
    | base64 -d > "$CA_FILE"

KC="$OUT/$NAME.kubeconfig"
KUBECONFIG="$KC" kubectl config set-credentials "$NAME" \
    --client-certificate="$OUT/$NAME.crt" \
    --client-key="$OUT/$NAME.key" \
    --embed-certs=true
KUBECONFIG="$KC" kubectl config set-cluster nekropolis \
    --server="$APISERVER" \
    --certificate-authority="$CA_FILE" \
    --embed-certs=true
KUBECONFIG="$KC" kubectl config set-context default --cluster=nekropolis --user="$NAME"
KUBECONFIG="$KC" kubectl config use-context default
chmod 600 "$KC"

trap - EXIT
echo "$KC"
