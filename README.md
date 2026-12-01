# 🧪 k3s-lab

> A single-node Kubernetes lab, run the GitOps way.
> **Git is the source of truth. Argo CD makes the cluster match it.**

![k3s](https://img.shields.io/badge/k3s-v1.37.2-FFC61C?logo=k3s&logoColor=black)
![Argo CD](https://img.shields.io/badge/Argo%20CD-v3.6.3-EF7B4D?logo=argo&logoColor=white)
![GitOps](https://img.shields.io/badge/GitOps-enabled-2ea44f?logo=git&logoColor=white)
![Fedora](https://img.shields.io/badge/Fedora-45-51A2DA?logo=fedora&logoColor=white)
![Hardened](https://img.shields.io/badge/pods-non--root%20%C2%B7%20seccomp-blueviolet?logo=kubernetes&logoColor=white)

A hands-on lab for learning Kubernetes and cloud security: workloads,
GitOps, RBAC, pod hardening and secret management, built one piece at a time
and written up in [`docs/`](docs/README.md) along the way.

---

## ⚙️ How it works

```mermaid
flowchart LR
    me([🧑‍💻 me]) -- git push --> gh[(GitHub<br/>k3s-lab)]
    gh -- watched by --> argo[🐙 Argo CD]
    argo -- syncs --> cs[code-server]
    argo -- syncs --> self[Argo CD itself]
    subgraph cluster [k3s cluster · node fedora]
        argo
        cs
        self
    end
```

1. Change a manifest and push to `main`.
2. Argo CD notices and applies it.
3. Manual `kubectl` edits get reverted (`selfHeal`). **Change git, not the cluster.**

Nothing is deleted automatically (`prune: false`), so a bad commit can't wipe data.

---

## 📦 What's running

| App | What it is | Managed by | Reach it |
|---|---|---|---|
| **code-server** `4.146.0` | VS Code in the browser | `argocd/code-server.yaml` | http://10.99.0.1:30880 |
| **Argo CD** `v3.6.3` | GitOps controller, manages itself | `argocd/argocd.yaml` | `kubectl port-forward svc/argocd-server -n argocd 8080:443` → https://localhost:8080 |

<details>
<summary><b>🔎 code-server details</b></summary>

| | |
|---|---|
| Image | `codercom/code-server:4.146.0` (pinned, never `latest`) |
| Storage | 10 Gi PVC on `local-path`, mounted at `/home/coder`; protected from prune and delete |
| Resources | requests `100m` CPU / `256Mi`, limit `1536Mi` |
| Service | NodePort `30880` |
| Identity | own ServiceAccount, bound to the built-in **`view`** ClusterRole (read-only `kubectl`) |
| Password | Secret `code-server-auth`, created by `scripts/bootstrap-secret.sh` (moving to Sealed Secrets) |

</details>

---

## 🌐 Access

The node uses a fixed lab IP, **`10.99.0.1`**, on a dummy interface (`k3s0`), so the
cluster works with or without Wi-Fi. That interface is set up on the host and
isn't part of this repo.

| Where you are | code-server URL |
|---|---|
| This laptop (online or offline) | http://10.99.0.1:30880 or http://localhost:30880 |
| Another device on the same Wi-Fi | `http://<laptop-wifi-ip>:30880` |

---

## 🛡️ Security baseline

Every Deployment in this repo:

- ✅ runs as **non-root** (`runAsNonRoot: true`)
- ✅ **blocks privilege escalation** (`allowPrivilegeEscalation: false`)
- ✅ **drops all Linux capabilities**
- ✅ uses the **`RuntimeDefault` seccomp** profile
- ✅ pins image tags and sets a **memory limit**
- ✅ gets its **own ServiceAccount** with the least access it needs

Secrets never go into git in plain text. For now they're created from a hidden
prompt; next they'll be committed **encrypted** with Sealed Secrets.

---

## 🗂️ Repo layout

```
k3s-lab/
├── apps/              🚀 one folder per workload (what runs)
│   └── code-server/
├── argocd/            🐙 Argo CD Applications (the "work orders")
├── infrastructure/    🧱 cluster-level tools
│   └── argocd/          Argo CD's own install (pinned upstream manifest)
├── scripts/           🔧 helpers run locally, never by Argo CD
├── templates/         📐 starter manifests with __PLACEHOLDERS__
└── docs/              📚 notes, cheat sheet and glossary
```

`docs/` and `templates/` never reach the cluster: Argo CD only deploys the folders
an Application points at.

---

## 🚀 Quick start: adding an app

```bash
# 1. render manifests from templates (fill in apps/<app>/values.sh first)
./scripts/render.sh <app>

# 2. create its password Secret, if it needs one
./scripts/bootstrap-secret.sh <app>

# 3. commit and push, then register it with Argo CD (once)
git add apps/<app> argocd/<app>.yaml && git commit -m "Add <app>" && git push
kubectl apply -f argocd/<app>.yaml

# 4. watch it go green
kubectl get applications -n argocd
```

---

## 🗺️ Roadmap

- [x] k3s + kubectl as a normal user
- [x] Argo CD installed, then **managing itself**
- [x] code-server deployed via GitOps, hardened, read-only RBAC
- [x] Works offline (fixed lab IP)
- [ ] 🔐 **Sealed Secrets**: encrypted secrets in git ← *in progress*
- [ ] 🔍 **Trivy**: image and cluster scanning (CLI, then a Job)
- [ ] 📜 ValidatingAdmissionPolicy guardrails (no `:latest`, memory limits required)
- [ ] ⎈ First app from a Helm chart
- [ ] 🐝 Cilium, Falco, cert-manager, monitoring: on a bigger cluster

Full checklist and notes: [`docs/README.md`](docs/README.md).

---

## 📚 Docs

| # | Topic |
|---|---|
| 00 | [Lab environment](docs/00-lab-environment.md) |
| 01 | [GitOps & Argo CD](docs/01-gitops-argocd.md) |
| 02 | [YAML & manifests](docs/02-yaml-and-manifests.md) |
| 03 | [Namespaces & labels](docs/03-namespaces-and-labels.md) |
| 04 | [Storage: PVCs](docs/04-storage-pvc.md) |
| 05 | [Deployments](docs/05-deployments.md) |
| 06 | [Templates, sed & validating](docs/06-templates-sed-validation.md) |
| 07 | [Manifests vs Kustomize vs Helm](docs/07-manifests-kustomize-helm.md) |
| -- | [Cheat sheet](docs/cheatsheet.md) · [Glossary](docs/glossary.md) |

---

<sub>Built to learn. Break it, read the logs, fix it, write it down. 🔁</sub>
