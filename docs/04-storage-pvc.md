# 04 · Storage: PersistentVolumeClaims

## Why

Containers are throwaway. When a pod restarts, anything written inside it is
gone. A **PVC** requests storage that lives outside the pod.

```
You write:   PVC   "I need 10Gi, ReadWriteOnce"
               ↓   the StorageClass fulfills it ("dynamic provisioning")
k3s makes:   PV    a real folder in /var/lib/rancher/k3s/storage/...
               ↓
Pod mounts it at a path (code-server: /home/coder) → data survives restarts
```

You only write the **claim**. The **PV** (PersistentVolume) is created for you.

## This cluster's StorageClass: `local-path`

```bash
kubectl get storageclass
```

| Setting | Value | What it means |
|---|---|---|
| provisioner | `rancher.io/local-path` | data is a plain folder on this machine's disk |
| binding mode | `WaitForFirstConsumer` | **PVC shows `Pending` until a pod uses it. Normal, not an error** |
| reclaim policy | `Delete` | **deleting the PVC deletes the data** |
| volume expansion | `false` | can't grow later, so pick a sensible size (local-path doesn't enforce it anyway) |
| access modes | `ReadWriteOnce` only | one node mounts it read-write |

**GitOps danger:** with Argo CD auto-prune, removing `pvc.yaml` from git deletes
the PVC, and the data goes with it.

## Access modes

| Mode | Meaning |
|---|---|
| `ReadWriteOnce` (RWO) | one node, read-write. **local-path supports only this** |
| `ReadOnlyMany` (ROX) | many nodes, read-only |
| `ReadWriteMany` (RWX) | many nodes, read-write (needs NFS, Longhorn, etc.) |

Because code-server's disk is RWO, its Deployment uses `replicas: 1` and the
`Recreate` strategy (see [05](05-deployments.md)).

## Key fields

| Field | code-server |
|---|---|
| `metadata.name` | `code-server-data`. The Deployment refers to it by this name |
| `metadata.namespace` | `code-server` |
| `spec.accessModes` | list: `- ReadWriteOnce` |
| `spec.storageClassName` | `local-path` |
| `spec.resources.requests.storage` | `10Gi` (Mi = mebibytes, Gi = gibibytes) |

## Checking it

```bash
kubectl get pvc -n code-server      # Pending until the pod starts, then Bound
kubectl get pv                      # the volume k3s created
kubectl describe pvc code-server-data -n code-server   # events explain problems
```

Template: [`templates/pvc.yaml`](../templates/pvc.yaml)
Docs: <https://kubernetes.io/docs/concepts/storage/persistent-volumes/#persistentvolumeclaims>
