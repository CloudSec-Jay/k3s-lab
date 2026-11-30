# Command cheat sheet

## Cluster & node

```bash
kubectl get nodes -o wide
kubectl top node
kubectl top pods -A
kubectl get pods -A
kubectl get storageclass
kubectl api-resources
```

## Looking at things

```bash
kubectl get <kind> -n <ns>                  # pods, svc, pvc, deploy, secret...
kubectl get <kind> <name> -n <ns> -o yaml   # full live object
kubectl describe <kind> <name> -n <ns>      # human summary + Events
kubectl get all -n <ns>
kubectl get <kind> -A -l <key>=<value>      # filter by label, all namespaces
kubectl get pods -n <ns> -w                 # watch live (Ctrl+C to stop)
```

## Pods & logs

```bash
kubectl logs <pod> -n <ns>
kubectl logs <pod> -n <ns> --previous       # before the last crash
kubectl logs -f deploy/<name> -n <ns>       # follow
kubectl exec -it <pod> -n <ns> -- sh        # shell inside the container
```

## Learning the schema

```bash
kubectl explain <kind>
kubectl explain <kind>.spec.<field>.<subfield>
```

## Validating (creates nothing)

```bash
kubectl apply --dry-run=client -f <file-or-folder>
kubectl apply --dry-run=server -f <file-or-folder>
kubectl kustomize apps/<app>/               # see what Kustomize will produce
grep -v '^\s*#' <file> | grep '__'          # leftover template placeholders
```

## Templates

```bash
sed -e 's/__APP__/<app>/g' templates/namespace.yaml > apps/<app>/namespace.yaml
sed -e 's/__APP__/<app>/g' -e 's/__VOLUME__/data/g' \
    -e 's/__SIZE__/10Gi/g' -e 's/__STORAGE_CLASS__/local-path/g' \
    templates/pvc.yaml > apps/<app>/pvc.yaml
```

## Secrets

```bash
kubectl create secret generic <name> -n <ns> --from-literal=KEY='value'
kubectl get secret <name> -n <ns> -o jsonpath='{.data.KEY}' | base64 -d; echo
```

## Argo CD

```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443   # then https://localhost:8080
kubectl get applications -n argocd
kubectl get pods -n argocd
```

## Host

```bash
free -h
ps aux --sort=-%mem | head -n 10
swapon --show && zramctl
df -h /
echo $?                                     # exit code of the last command
```

## GitHub

```bash
gh repo view --web          # open the repo in the browser
gh auth status
git status
```
