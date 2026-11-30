# 03 · Namespaces & labels

## Namespaces

A namespace is a **folder inside the cluster**. Each app gets its own:
`code-server`, `argocd`, `kube-system`...

- Keeps apps separate, and names only need to be unique within one namespace.
- `kubectl ... -n code-server` works inside it; `-A` means all namespaces.
- `kubectl delete namespace code-server` removes **everything** in it,
  PVC data included. Be careful.
- A Namespace has **no `spec`**; there's nothing to configure.

Naming rules (RFC 1123): lowercase letters, numbers and `-`; start and end
with a letter or number; max 63 characters.

```bash
kubectl get ns
kubectl get all -n code-server
```

Template: [`templates/namespace.yaml`](../templates/namespace.yaml)
Docs: <https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/>

## Labels

Labels are **key/value tags for finding, filtering and grouping** objects.
Kubernetes doesn't care what they say; they're for you, your tools, and
selectors.

### What this lab uses

| Label | Value | Answers |
|---|---|---|
| `app.kubernetes.io/name` | `code-server` | what app is this? |
| `app.kubernetes.io/component` | `storage`, `ide`, ... | what role does this object play? |
| `app.kubernetes.io/part-of` | `k3s-lab` | which bigger system? |
| `app.kubernetes.io/managed-by` | `argocd` | which tool deploys it? |

From the [recommended labels](https://kubernetes.io/docs/concepts/overview/working-with-objects/common-labels/).
You can invent your own too (`environment: lab`, `owner: jay`, `tier: tools`).

```bash
kubectl get ns -l app.kubernetes.io/part-of=k3s-lab
kubectl get all -A -l app.kubernetes.io/name=code-server
```

### Rules

- Key: optional `prefix/` plus a name of up to 63 characters (letters,
  numbers, `-`, `_`, `.`).
- Value: up to 63 characters, same characters, or empty. **No spaces.**
- Long text (descriptions, URLs) goes in `metadata.annotations`, which is
  not searchable with `-l`.

### Cautions

1. **Labels don't inherit.** A label on the namespace doesn't reach the pods
   inside it. Each object carries its own.
2. **In Deployments and Services, labels do real work.** Selectors match
   pods by label, and a mismatch means "no pods found." See
   [05](05-deployments.md).
3. **Don't hand-set `app.kubernetes.io/instance`.** Some Argo CD setups use it
   to track which Application owns an object.
