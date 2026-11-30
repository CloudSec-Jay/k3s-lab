# 05 · Deployments

A **Deployment** says "keep N copies of this container running." If a pod
crashes or the node reboots, Kubernetes recreates it.

```
Deployment     "keep 1 code-server running"
  └─ ReplicaSet   (made for you; one per version of the pod template)
       └─ Pod     (made for you; the running container)
            ├─ mounts PVC   code-server-data  → /home/coder
            └─ reads Secret code-server-auth  → env var PASSWORD
```

`apiVersion: apps/v1`, `kind: Deployment`.

## The parts

| Section | What it does | code-server |
|---|---|---|
| `replicas` | how many pods | `1`. The RWO disk allows only one |
| `strategy.type` | how updates roll out | **`Recreate`**. The default `RollingUpdate` starts the new pod before stopping the old one, and two pods fight over an RWO disk |
| `selector.matchLabels` | which pods this Deployment owns | **must match `template.metadata.labels` exactly** |
| `template` | the pod blueprint | everything below lives inside it |
| `containers[].image` | what to run | `codercom/code-server:4.146.0`. **Pin versions, never `latest`** |
| `containers[].ports` | the port the app listens on | `8080` |
| `containers[].env` | environment variables | `PASSWORD` from a Secret (`valueFrom.secretKeyRef`) |
| `volumes` | names the PVC for this pod | `persistentVolumeClaim.claimName: code-server-data` |
| `volumeMounts` | where the volume appears in the container | `/home/coder` |
| `resources.requests` | guaranteed CPU/RAM; used for scheduling | e.g. `memory: 256Mi` |
| `resources.limits` | the ceiling; going over RAM gets the container killed (OOMKilled) | e.g. `memory: 2Gi` |
| `readinessProbe` | "ready for traffic?" Not ready means no traffic, no restart | HTTP GET `/healthz` on `8080` |
| `livenessProbe` | "still alive?" Fails mean a restart | HTTP GET `/healthz` on `8080` |

## code-server facts

From <https://coder.com/docs/code-server/install#docker>:

- listens on port **8080**
- password comes from the env var **`PASSWORD`**
- user data and config live in **`/home/coder`** (runs as user `coder`, uid 1000)

## Names that must match across files

A typo here means "not found" errors at runtime, not at dry-run time.

| Deployment field | Must equal |
|---|---|
| `metadata.namespace` | `namespace.yaml` → `metadata.name` |
| `volumes[].persistentVolumeClaim.claimName` | `pvc.yaml` → `metadata.name` |
| `volumes[].name` | `volumeMounts[].name` (same file) |
| `env[].valueFrom.secretKeyRef.name` / `.key` | the Secret's name and key |
| `selector.matchLabels` | `template.metadata.labels` (same file) |
| `template.metadata.labels` | `service.yaml` → `spec.selector` |

## The password Secret (never in git)

Created by hand, once, after the namespace exists:

```bash
kubectl create secret generic code-server-auth -n code-server \
  --from-literal=PASSWORD='choose-a-strong-one'
```

Until it exists, the pod shows `CreateContainerConfigError`. That's expected,
and fixed by creating the Secret.

## Debugging a pod

```bash
kubectl get pods -n code-server
kubectl describe pod <pod> -n code-server     # Events at the bottom explain most problems
kubectl logs <pod> -n code-server
kubectl logs <pod> -n code-server --previous  # logs from before the last crash
```

| Status | Usual cause |
|---|---|
| `Pending` | can't schedule: PVC problem, or requests too big for the node |
| `ImagePullBackOff` | wrong image name or tag |
| `CreateContainerConfigError` | missing Secret or key |
| `CrashLoopBackOff` | app starts then dies; read `logs --previous` |
| `OOMKilled` | went over the memory limit |
| Running but `0/1` READY | readiness probe failing |

## Explore

```bash
kubectl explain deployment.spec
kubectl explain deployment.spec.strategy
kubectl explain deployment.spec.template.spec.containers.env.valueFrom.secretKeyRef
kubectl explain deployment.spec.template.spec.containers.volumeMounts
```

Docs: [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/) ·
[Secrets as env vars](https://kubernetes.io/docs/concepts/configuration/secret/#using-secrets-as-environment-variables) ·
[Resources](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/) ·
[Probes](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/)
