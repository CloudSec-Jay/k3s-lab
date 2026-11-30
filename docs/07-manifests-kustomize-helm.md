# 07 · Manifests vs Kustomize vs Helm

In GitOps **the manifests are the product**. Argo CD doesn't know how to run
anything; it applies whatever YAML the repo produces. The question is who
writes that YAML.

## Three levels

| Approach | You write | Who writes the Deployment etc. |
|---|---|---|
| **Raw manifests** | every file | you |
| **Kustomize** | a `kustomization.yaml` listing resources and your patches | you (your own apps) or upstream (their YAML) |
| **Helm chart** | an Argo CD `Application` + a short `values.yaml` | the chart's authors |

## What people usually do

| Deploying | Approach |
|---|---|
| third-party app **with a Helm chart** (Grafana, Postgres, cert-manager, code-server) | Helm chart + your values |
| third-party app that ships **plain YAML** (Argo CD, many operators) | Kustomize: their YAML as the base (pinned URL) + your patches |
| a chart that doesn't expose the setting you need | Kustomize patches on top of the chart |
| **your own** apps | your own manifests, as a Kustomize base + overlays |

## Kustomize: other people's YAML + your patches

You don't copy their YAML. You point at it, pinned to a version:

```
resources:  → their install.yaml at a release tag (URL)
patches:    → your small changes (limits, labels, service type...)
```

- Upgrading = bump the version in one line; your patches still apply.
- The repo shows only how *your* setup differs from stock.
- Argo CD runs Kustomize natively. Build it locally to see the output:
  `kubectl kustomize apps/code-server/`

**Planned exercise:** move the hand-applied Argo CD install into
`infrastructure/argocd/kustomization.yaml` so Argo CD manages its own upgrades.

## Why learn raw manifests first

Patches and Helm values are written *against* Deployments, Services and
PVCs. Once you've written those yourself, charts, error messages and the Argo
CD resource tree all make sense. Without that, Helm is a black box.

Plan: finish code-server with raw manifests, then deploy the **next** app with
a Helm chart through Argo CD and compare.

## Links

- Kustomize: [kustomization reference](https://kubectl.docs.kubernetes.io/references/kustomize/kustomization/) ·
  [resources](https://kubectl.docs.kubernetes.io/references/kustomize/kustomization/resource/) ·
  [patches](https://kubectl.docs.kubernetes.io/references/kustomize/kustomization/patches/)
- Argo CD: [Kustomize](https://argo-cd.readthedocs.io/en/stable/user-guide/kustomize/) ·
  [Helm](https://argo-cd.readthedocs.io/en/stable/user-guide/helm/)
- code-server Helm chart: <https://github.com/coder/code-server/tree/main/ci/helm-chart>
