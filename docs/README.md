# k3s-lab docs

Reference notes from building this lab. Read in order the first time; jump
around later.

| # | Doc | What's in it |
|---|---|---|
| 00 | [Lab environment](00-lab-environment.md) | The machine, k3s, memory/zram, kubectl setup |
| 01 | [GitOps & Argo CD](01-gitops-argocd.md) | How the pieces fit, installing and reaching Argo CD |
| 02 | [YAML & manifest basics](02-yaml-and-manifests.md) | YAML syntax, the 4 fields every manifest has, `kubectl explain` |
| 03 | [Namespaces & labels](03-namespaces-and-labels.md) | What namespaces are, which labels to use |
| 04 | [Storage: PVCs](04-storage-pvc.md) | PVC → StorageClass → PV, k3s `local-path` gotchas |
| 05 | [Deployments](05-deployments.md) | Pods, selectors, probes, resources, how files reference each other |
| 06 | [Templates, sed & validating](06-templates-sed-validation.md) | Using `templates/`, `sed s///g`, dry runs, shell gotchas |
| 07 | [Manifests vs Kustomize vs Helm](07-manifests-kustomize-helm.md) | Who writes the YAML, and when to use which |
| -- | [Command cheat sheet](cheatsheet.md) | Every command we've used, grouped |
| -- | [Glossary](glossary.md) | Terms in one line each |

## Repo layout

```
k3s-lab/
├── apps/             one folder per workload (what runs)
│   └── code-server/
├── argocd/           Argo CD Application files (how Argo CD finds apps)
├── infrastructure/   cluster-level things (Cilium, cert-manager, ...) later
├── scripts/          helper tools (render.sh); run locally, never by Argo CD
├── templates/        reusable starter manifests with __PLACEHOLDERS__
└── docs/             you are here
```

Argo CD only deploys the folders an `Application` points at, so `docs/` and
`templates/` never reach the cluster.

## Progress

- [x] kubectl working as a normal user
- [x] Argo CD installed, UI reachable with port-forward
- [x] `apps/code-server/namespace.yaml`
- [x] `apps/code-server/pvc.yaml`
- [x] `apps/code-server/deployment.yaml`
- [x] `scripts/render.sh` + `apps/code-server/values.sh` (renders all three from `templates/`)
- [x] `scripts/bootstrap-secret.sh` (creates the password Secret from a hidden prompt)
- [x] Run it: `./scripts/bootstrap-secret.sh code-server`
- [x] `apps/code-server/service.yaml` (NodePort 30880)
- [x] `apps/code-server/kustomization.yaml`
- [x] `argocd/code-server.yaml` (the Argo CD Application; selfHeal on, prune off)
- [x] PVC protected with `argocd.argoproj.io/sync-options: Prune=false,Delete=false`
- [x] Push, sync, open code-server in the browser: **http://10.0.0.2:30880** (Synced + Healthy, ~91 Mi idle)
- [ ] Later: Argo CD manages itself from `infrastructure/argocd/`
- [ ] Later: next app via a Helm chart
- [ ] Later: **Sealed Secrets** in `infrastructure/sealed-secrets/`, so `code-server-auth` can live in git encrypted (back up the controller's private key!)
- [ ] Later: **ValidatingAdmissionPolicy** rules in `infrastructure/policies/` (built in, zero RAM; use `Warn` first):
  no `:latest` tags · `resources.limits.memory` required · `part-of: k3s-lab` label required.
  Kyverno only if image-signature checks, generate rules, or reports are needed.
  [VAP docs](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/) · [CEL](https://kubernetes.io/docs/reference/using-api/cel/)
- [ ] Later: **Cilium upgrade** (its own project, after code-server works)
  - disable k3s flannel, Traefik and ServiceLB (`svclb-*`); turn on Cilium kube-proxy replacement
  - cilium-operator at 1 replica (single node); skip Hubble at first to save RAM
  - expected cost: roughly +0.3–0.5 GB RAM (agent, operator, Envoy); Hubble adds ~0.1–0.15 GB
  - then move apps off NodePort: `SERVICE_TYPE` in each `values.sh` → LoadBalancer (LB-IPAM + L2 announcements) or a Gateway
  - docs: [kube-proxy replacement](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/) ·
    [LB-IPAM](https://docs.cilium.io/en/stable/network/lb-ipam/) ·
    [L2 announcements](https://docs.cilium.io/en/stable/network/l2-announcements/) ·
    [Gateway API](https://docs.cilium.io/en/stable/network/servicemesh/gateway-api/gateway-api/)
