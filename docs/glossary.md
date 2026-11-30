# Glossary

| Term | One line |
|---|---|
| **Annotation** | Key/value metadata like a label, but for long text; not searchable with `-l` |
| **Application** (Argo CD) | An Argo CD object: "watch this repo path, deploy it into this namespace" |
| **App of apps** | One Argo CD Application that deploys other Application files |
| **apiVersion** | Which API group/version defines an object (`v1`, `apps/v1`) |
| **CNI** | The cluster's pod networking plugin (flannel today, Cilium planned) |
| **ClusterIP** | Default Service type; reachable only inside the cluster |
| **Container image** | The packaged app to run, e.g. `codercom/code-server:4.146.0` |
| **Deployment** | Keeps N identical pods running, and handles updates |
| **Dry run** | Validate a manifest without creating anything (`--dry-run=client` or `=server`) |
| **Dynamic provisioning** | A StorageClass creating a PV automatically for a PVC |
| **GitOps** | Git is the source of truth; a controller makes the cluster match it |
| **Helm chart** | A packaged, configurable set of manifests; you supply `values.yaml` |
| **Ingress / Gateway** | Hostname/path-based HTTP routing into the cluster |
| **k3s** | A lightweight Kubernetes distribution (single binary) |
| **kubeconfig** | File with the API server address + credentials that kubectl uses |
| **Kustomize** | Builds manifests from bases + patches, no templating language |
| **Label** | Key/value tag for finding and selecting objects |
| **Limit** | Max CPU/RAM a container may use; going over RAM means OOMKilled |
| **Liveness probe** | Health check; failing restarts the container |
| **local-path** | k3s's default StorageClass; volumes are folders on the node's disk |
| **Manifest** | A YAML file describing a Kubernetes object |
| **Namespace** | A folder inside the cluster that groups an app's objects |
| **NodePort** | Service type that opens a port (30000–32767) on every node |
| **Pod** | The smallest runnable unit: one or more containers together |
| **Port-forward** | kubectl tunnel from a local port to a Service/pod while it runs |
| **Prune** (Argo CD) | Delete cluster objects whose file was removed from git |
| **PV** | PersistentVolume: an actual piece of storage |
| **PVC** | PersistentVolumeClaim: a request for storage |
| **Readiness probe** | Health check; failing stops traffic to the pod (no restart) |
| **Reclaim policy** | What happens to a PV's data when its PVC is deleted (`Delete` / `Retain`) |
| **ReplicaSet** | Made by a Deployment; keeps the pod count for one pod version |
| **Request** | Guaranteed CPU/RAM; the scheduler uses it to place pods |
| **RWO** | ReadWriteOnce access mode: one node mounts the volume read-write |
| **Secret** | Holds sensitive values; base64-encoded, **not encrypted** |
| **Selector** | A label query, e.g. how a Service or Deployment finds its pods |
| **Service** | A stable network address in front of a set of pods |
| **StorageClass** | Describes how to provision volumes (who, binding mode, reclaim policy) |
| **Sync** (Argo CD) | Applying git's state to the cluster |
| **WaitForFirstConsumer** | Binding mode: the PVC stays Pending until a pod uses it |
| **zram** | Compressed swap kept in RAM; Fedora's default |
