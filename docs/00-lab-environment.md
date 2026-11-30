# 00 · Lab environment

## The machine

| Thing | Value |
|---|---|
| OS | Fedora 45 |
| Kubernetes | k3s (single node, node name `fedora`) |
| CPU | 8 cores |
| RAM | 7.3 GiB, plus 7.3 GiB zram swap |
| Disk | ~236 GB, k3s volumes stored in `/var/lib/rancher/k3s/storage` |
| Network (today) | flannel CNI + Traefik ingress (k3s defaults) |
| Network (planned) | Cilium CNI; Traefik will be disabled |

Because Traefik is going away, apps are exposed with **NodePort** Services,
which work the same under any CNI.

## Memory: read the right column

```bash
free -h
```

| Column | Meaning |
|---|---|
| total | physical RAM |
| used | in use by programs |
| free | totally unused. Usually small, and that's fine |
| buff/cache | disk cache Linux gives back when needed |
| **available** | **what new programs can actually get. Watch this one** |

What uses RAM on this machine: Firefox (the biggest by far; each tab is an
`Isolated Web Content` process, check `about:processes`), Claude Code
sessions, and k3s itself (~0.9 GB).

```bash
ps aux --sort=-%mem | head -n 10     # top memory users
kubectl top node                     # cluster view of the node
kubectl top pods -A                  # memory per pod (metrics-server ships with k3s)
```

## Swap is zram (compressed RAM, not disk)

```bash
swapon --show
zramctl
```

`/dev/zram0` compresses idle memory pages and keeps them **in RAM**. It's
fast, unlike disk swap. Fedora sets it up by default. A ratio of DATA to TOTAL
of about 3:1 is normal.

- Leave it alone; it's a good default.
- Optional tweak: `zstd` compresses better than `lzo-rle`. The setting is in
  `/etc/systemd/zram-generator.conf` (`man zram-generator.conf`).
- kubelet's default (`NoSwap`) keeps **pods** from using swap, so containers
  stay inside their memory limits. Desktop apps still benefit.

## kubectl as a normal user

**Problem:** `kubectl` failed with `permission denied` on
`/etc/rancher/k3s/k3s.yaml`.

**Why:** kubectl needs a *kubeconfig* (API server address + certificates +
admin credentials). k3s writes it root-only (`-rw-------`) on purpose: whoever
holds it is cluster admin.

**Fix:** give your user its own copy. Run in a **normal terminal**, because
`sudo` needs to prompt for your password, which the Claude Code `!` prompt
can't do:

```bash
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $USER:$USER ~/.kube/config
chmod 600 ~/.kube/config
```

**k3s gotcha:** `/usr/local/bin/kubectl` is a symlink to `k3s`, and k3s's
kubectl prefers `/etc/rancher/k3s/k3s.yaml` over `~/.kube/config`. Point it
at your copy explicitly:

```bash
echo 'export KUBECONFIG=$HOME/.kube/config' >> ~/.bashrc
source ~/.bashrc
kubectl get nodes        # should show "fedora   Ready"
```

**Symptoms and what they mean:**

| Error | Cause |
|---|---|
| `permission denied ... k3s.yaml` | `KUBECONFIG` not set, so it's reading the root-only file |
| `connection refused ... localhost:8080` | `KUBECONFIG` points at a file that doesn't exist (the copy didn't happen) |
| certificate errors | k3s was reinstalled and made new certs; redo the copy |

**Lesson:** check each step actually worked. Use `ls -l <file>` to see that
it exists and who owns it, and `echo $?` right after a command (0 = success).
