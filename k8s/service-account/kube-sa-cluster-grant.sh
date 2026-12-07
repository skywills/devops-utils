#!/usr/bin/env bash
# Grant a ServiceAccount narrow CLUSTER-SCOPE permissions that a namespaced RoleBinding cannot reach.
#
# Why this exists: kube-sa-create.sh -r namespace binds the built-in `admin` ClusterRole through a
# namespaced RoleBinding. In Kubernetes RBAC a RoleBinding only confers rights inside its own namespace,
# even when it references a ClusterRole. So any cluster-scoped object a chart manages - StorageClass,
# PersistentVolume, Namespace, ClusterRole... - stays unreachable and `helm upgrade` dies on the first
# read-back:
#
#   storageclasses.storage.k8s.io "..." is forbidden: User "system:serviceaccount:ns:sa"
#   cannot get resource "storageclasses" in API group "storage.k8s.io" at the cluster scope
#
# -r cluster in kube-sa-create.sh would also fix it, but hands out cluster-admin. This script grants
# only the specific resources you name, and nothing else.
#
# Usage: kube-sa-cluster-grant.sh [-s sa-name] [-n namespace] [-N grant-name]
#                                 [-r group/resource[,group/resource...]] [-v verbs]
#                                 [--dry-run] [-y]
#   -s  ServiceAccount name to grant (default: asked)
#   -n  namespace the ServiceAccount lives in (default: asked)
#   -N  name for the ClusterRole/ClusterRoleBinding created (default: <sa>-cluster-grant)
#   -r  resources to grant, as group/resource pairs, comma-separated. Repeatable.
#       Default is the pair Helm deploys of storage-backed charts need:
#         storage.k8s.io/storageclasses,/persistentvolumes
#       Use "" for the core group, e.g. ',/persistentvolumes' or ',/namespaces'.
#   -v  verbs to grant (default: get,list,watch,create,delete,patch,update)
#   --dry-run  print the manifests and exit without touching the cluster
#   -y  do not ask for confirmation
#
# Examples:
#   kube-sa-cluster-grant.sh -s deploy-sa -n deploy
#   kube-sa-cluster-grant.sh -s ci-sa -n ci -r ',/namespaces' -v get,list,watch
#   kube-sa-cluster-grant.sh -s deploy-sa -n deploy --dry-run
#
# Requires a kubeconfig with rights to create ClusterRoles - the target account normally cannot do this
# for itself, which is deliberate: an account that could widen its own permissions would be a bad idea.
set -euo pipefail

sa='' namespace='' grant='' resources='' verbs='get,list,watch,create,delete,patch,update'
dry_run=false assume_yes=false

# Strip --dry-run before getopts sees it: getopts rejects long options outright.
args=()
for a in "$@"; do
    if [ "$a" = "--dry-run" ]; then dry_run=true; else args+=("$a"); fi
done
set -- "${args[@]+"${args[@]}"}"

while getopts 's:n:N:r:v:yh' opt; do
    case "$opt" in
        s) sa="$OPTARG" ;;
        n) namespace="$OPTARG" ;;
        N) grant="$OPTARG" ;;
        r) resources="${resources:+$resources,}$OPTARG" ;;
        v) verbs="$OPTARG" ;;
        y) assume_yes=true ;;
        h) sed -n '2,36p' "$0"; exit 0 ;;
        *) exit 2 ;;
    esac
done

ask() { # ask <prompt> <default>
    local reply
    read -r -p "$1 [$2]: " reply
    printf '%s' "${reply:-$2}"
}
die() { echo "error: $*" >&2; exit 1; }
valid_name() { [[ "$1" =~ ^[a-z0-9]([-a-z0-9]*[a-z0-9])?$ ]] && [ "${#1}" -le 63 ]; }

command -v kubectl >/dev/null || die "kubectl not found on PATH"
context="$(kubectl config current-context 2>/dev/null)" || die "no current kubectl context"

[ -n "$sa" ] || sa="$(ask 'ServiceAccount name' '')"
[ -n "$namespace" ] || namespace="$(ask 'Namespace the ServiceAccount lives in' '')"
[ -n "$grant" ] || grant="${sa}-cluster-grant"
[ -n "$resources" ] || resources='storage.k8s.io/storageclasses,/persistentvolumes'

valid_name "$sa" || die "invalid ServiceAccount name: $sa"
valid_name "$namespace" || die "invalid namespace: $namespace"
valid_name "$grant" || die "invalid grant name: $grant"

# Split "group/resource" pairs. The core group is written as "/resource".
declare -a groups=() resnames=()
IFS=',' read -r -a pairs <<< "$resources"
for p in "${pairs[@]}"; do
    [ -n "$p" ] || continue
    [[ "$p" == */* ]] || die "resource must be group/resource, got: $p (use a leading / for the core group)"
    g="${p%%/*}"; r="${p##*/}"
    [ -n "$r" ] || die "empty resource name in: $p"
    groups+=("$g"); resnames+=("$r")
done
[ "${#groups[@]}" -gt 0 ] || die "no resources given"

IFS=',' read -r -a verblist <<< "$verbs"
for v in "${verblist[@]}"; do [ -n "$v" ] || die "empty verb in: $verbs"; done

manifest() {
    local i g r v
    echo "apiVersion: rbac.authorization.k8s.io/v1"
    echo "kind: ClusterRole"
    echo "metadata:"
    echo "  name: $grant"
    echo "rules:"
    for i in "${!groups[@]}"; do
        g="${groups[$i]}"; r="${resnames[$i]}"
        echo "  - apiGroups:"
        echo "      - \"$g\""
        echo "    resources:"
        echo "      - \"$r\""
        echo "    verbs:"
        for v in "${verblist[@]}"; do echo "      - \"$v\""; done
    done
    echo "---"
    echo "apiVersion: rbac.authorization.k8s.io/v1"
    echo "kind: ClusterRoleBinding"
    echo "metadata:"
    echo "  name: $grant"
    echo "roleRef:"
    echo "  apiGroup: rbac.authorization.k8s.io"
    echo "  kind: ClusterRole"
    echo "  name: $grant"
    echo "subjects:"
    echo "  - kind: ServiceAccount"
    echo "    name: $sa"
    echo "    namespace: $namespace"
}

echo
echo "Context:        $context"
echo "ServiceAccount: $namespace/$sa"
echo "Grant:          ClusterRole/ClusterRoleBinding $grant"
for i in "${!groups[@]}"; do
    echo "  grants          ${groups[$i]}/${resnames[$i]}  [${verbs}]"
done
echo "Dry run:        $dry_run"

if [ "$dry_run" = true ]; then
    manifest
    exit 0
fi

if [ "$assume_yes" != true ]; then
    echo
    [ "$(ask 'Apply to this cluster? (y/N)' 'N')" = y ] || { echo "aborted"; exit 1; }
fi

# The account must already exist; creating it here would hide a typo in -s/-n.
kubectl -n "$namespace" get serviceaccount "$sa" >/dev/null 2>&1 \
    || die "ServiceAccount $namespace/$sa not found - create it with kube-sa-create.sh first"

manifest | kubectl apply -f -

echo
echo "Verifying as the granted account (--as does not need its token):"
for i in "${!groups[@]}"; do
    printf '  can-i get %s: ' "${resnames[$i]}"
    kubectl auth can-i get "${resnames[$i]}" --as="system:serviceaccount:$namespace:$sa" 2>&1 | tail -1
done
