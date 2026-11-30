# 01 · GitOps & Argo CD

## The idea

```
You write YAML ──git push──▶ GitHub repo ◀──polls── Argo CD (in k3s) ──applies──▶ pods
```

- **Git is the source of truth.** The cluster should look exactly like the repo.
- **Argo CD** runs inside the cluster, watches folders in the repo, and keeps
  the cluster matching them. You don't `kubectl apply` your apps yourself.
- **Argo CD only reads GitHub,** never your local folder. Unpushed work is
  invisible to it. Push when you're ready for it to deploy.
- The repo is **public**, so Argo CD can read it with no credentials. That
  means **no secrets in git, ever.**

## Installing Argo CD (the one manual step)

Argo CD can't deploy itself before it exists. It's installed once by hand:
<https://argo-cd.readthedocs.io/en/stable/getting_started/>

```bash
kubectl get pods -n argocd -w       # watch until all Running, then Ctrl+C
kubectl top pods -n argocd          # what it costs in RAM (~0.5–1 GB total)
```

Its 7 pods: `application-controller` (does the syncing), `repo-server` (reads
git, renders Kustomize/Helm), `server` (UI + API), `redis` (cache),
`dex-server` (SSO login), `applicationset-controller`, `notifications-controller`.

Later: move this install into `infrastructure/argocd/` with Kustomize so Argo
CD manages its own upgrades (see [07](07-manifests-kustomize-helm.md)).

## Reaching the UI

`argocd-server` is a **ClusterIP** Service, an address that only exists
inside the cluster. Your browser is outside, so it can't connect directly.

| Way in | How | Use for |
|---|---|---|
| **port-forward** | kubectl tunnels a local port to the Service while the command runs | Argo CD (admin tools) |
| NodePort | opens a port (30000–32767) on the machine | code-server |
| Ingress / Gateway | hostname-based routing | later, with Cilium |

```bash
# Terminal 1: leave this running; Ctrl+C closes the tunnel
kubectl port-forward svc/argocd-server -n argocd 8080:443
#                    └─ local 8080 → the Service's port 443

# Terminal 2: get the generated admin password
kubectl get secret argocd-initial-admin-secret -n argocd \
  -o jsonpath='{.data.password}' | base64 -d; echo
```

Open <https://localhost:8080>, accept the self-signed certificate warning,
and log in as `admin`.

Then **change the password** (User Info → Update Password) and delete the
initial secret:

```bash
kubectl delete secret argocd-initial-admin-secret -n argocd
```

> **Secrets are base64-encoded, not encrypted.** Anyone who can read the
> Secret can decode it. That's why they never go in a public repo.

## UI vs CLI vs git

| Tool | Use it for |
|---|---|
| **git + editor** | defining *what* runs. All real changes |
| **kubectl** | bootstrapping the first Application, debugging, logs |
| **Argo CD UI** | *seeing* what's happening: sync status, the resource tree, diffs, errors |
| `argocd` CLI | scripting (`argocd app list`, `argocd app sync`). Optional; [install](https://argo-cd.readthedocs.io/en/stable/cli_installation/) |

**Don't click "+ New App" in the UI** for real apps. Click-made apps live only
in the cluster, not in git, and vanish if you rebuild. Write
`argocd/<app>.yaml` instead.

## Growing the lab

Adding an app:
1. `apps/<name>/` with its manifests
2. `argocd/<name>.yaml` pointing at that folder
3. push

With several apps, **app of apps**: one Application watches `argocd/` itself,
so a new file there deploys a new app automatically.
<https://argo-cd.readthedocs.io/en/stable/operator-manual/cluster-bootstrapping/>

## Data safety warning

If an Application has **auto-prune** on, deleting a file from git deletes
that object from the cluster. For a PVC with `reclaimPolicy: Delete`, that
**deletes your data**. Guard PVCs when writing the Application.
