# 02 · YAML & manifest basics

## The 4 fields every manifest has

| Field | Question it answers | Example |
|---|---|---|
| `apiVersion` | which API version defines this object? | `v1`, `apps/v1` |
| `kind` | what type of object? (case-sensitive) | `Namespace`, `Deployment` |
| `metadata` | its identity: name, namespace, labels | `name: code-server` |
| `spec` | how it should behave (some kinds have none) | replicas, containers... |

Plain `v1` = the core API group (Namespace, Pod, Service, Secret, PVC).
Others have a group: Deployments are `apps/v1`.

## Kubernetes documents itself

```bash
kubectl explain namespace                 # top of output: KIND and VERSION
kubectl explain deployment.spec           # drill into any field with dots
kubectl explain pvc.spec.accessModes      # <[]string> = a list of strings
kubectl api-resources                     # every kind, its short name, API group
```

**`kubectl explain` output is documentation, not a manifest.** `KIND:` and
`VERSION:` are help-text labels. In a manifest they become lowercase `kind:`
and `apiVersion:`. Pasting the explain output as-is gives
`[apiVersion not set, kind not set]`.

How to read the type hints:

| Hint | Means | YAML |
|---|---|---|
| `<string>` | one value | `name: foo` |
| `<Object>` | nested keys | `metadata:` then indented children |
| `<[]string>` | list of values | `- ReadWriteOnce` |
| `<[]Object>` | list of objects | `- name: foo` then sibling keys indented under it |
| `<map[string]string>` | any key/value pairs | `labels:` then `key: value` lines |
| `-required-` | must be set | |

## YAML rules that trip everyone up

- **Spaces only, never tabs.** Use 2 spaces per level.
- **A child is indented one level under its parent.** `name` goes *under*
  `metadata`, not beside it.
- **`key: value` needs a space after the colon.**
- **Lists use `- `:**

  ```yaml
  accessModes:
    - ReadWriteOnce       # a one-item list still needs the dash
  ```

- **A list of objects:** the dash starts each object, and its other keys line
  up with the first one:

  ```yaml
  containers:
    - name: code-server
      image: codercom/code-server:4.146.0   # lines up with "name"
  ```

- **Comments start with `#`.**
- **Several objects in one file** are separated by a line containing `---`.

## Things that live in a namespace vs not

| Namespaced (need `metadata.namespace`) | Cluster-wide (no namespace) |
|---|---|
| Deployment, Pod, Service, PVC, Secret, ConfigMap | Namespace, PersistentVolume, StorageClass, Node |

`kubectl api-resources --namespaced=false` lists the cluster-wide ones.

## Editor tip (nano)

`>` at the end of a line in nano means "the line continues off-screen," and
isn't part of the file. **Ctrl+O, Enter** saves; **Ctrl+X** exits. Edits
don't exist on disk until you save.
