# =============================================================================
# VALUES: code-server
# -----------------------------------------------------------------------------
# The answers that fill the blanks in templates/*.yaml for this app.
# Each variable fills the placeholder with the same name: IMAGE -> __IMAGE__
#
# This file is DATA, not a program. Don't run it directly; scripts/render.sh
# loads it with:   source apps/code-server/values.sh
#
# RULES (it's bash syntax)
#   - NAME=value with NO spaces around "="     (APP = x is an error)
#   - quote values that contain spaces or special characters
#   - NO SECRETS HERE. This file goes to a public repo. The password is
#     created by hand as the Secret "$APP-auth" (see docs/05-deployments.md).
# =============================================================================

# --- identity (all templates) ------------------------------------------------
APP=code-server                        # app name; also the namespace
COMPONENT=ide                          # role of this workload

# --- container (deployment.yaml) ---------------------------------------------
IMAGE=codercom/code-server:4.146.0     # pin the tag; bump it here to upgrade
PORT=8080                              # code-server listens on 8080
HEALTH_PATH=/healthz                   # code-server's health endpoint
SECRET_ENV=PASSWORD                    # env var code-server reads its password from

# --- storage (pvc.yaml + deployment.yaml) ------------------------------------
VOLUME=data                            # PVC name becomes code-server-data
SIZE=10Gi                              # local-path can't grow later; pick generously
STORAGE_CLASS=local-path               # k3s default (kubectl get storageclass)
MOUNT_PATH=/home/coder                 # code-server keeps files + settings here

# --- resources (deployment.yaml) ---------------------------------------------
# Node has ~7 GiB RAM total. Check usage after deploy: kubectl top pods -n code-server
CPU_REQUEST=100m                       # 1000m = 1 core
MEM_REQUEST=256Mi                      # guaranteed
MEM_LIMIT=1536Mi                          # above this the container is OOMKilled

# --- security (deployment.yaml) ----------------------------------------------
# uid of the image's "coder" user. With the hardened securityContext, sudo
# and apt no longer work in code-server; install tools into ~/.local/bin.
RUN_AS_USER=1000

# --- services (service.yaml) -------------------------------------------------
SERVICE_TYPE=NodePort                  # NodePort now; LoadBalancer/ClusterIP after Cilium
NODE_PORT=30880                        # machine port

# --- identity (serviceaccount.yaml) ------------------------------------------
# true = mount an API token so kubectl inside code-server works. Permissions
# come ONLY from apps/code-server/clusterrolebinding.yaml (read-only "view").
# Most apps should use false.
AUTOMOUNT_TOKEN=true
