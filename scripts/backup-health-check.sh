#!/usr/bin/env bash
set -euo pipefail
terraform -chdir=./terraform fmt -check -recursive
terraform -chdir=./terraform init -backend=false
terraform -chdir=./terraform validate
echo "[OK] Backup Terraform configuration validated."
