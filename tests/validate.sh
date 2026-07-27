#!/usr/bin/env bash

set -euo pipefail

terraform fmt -check -recursive

for example in examples/*; do
  terraform -chdir="$example" init -backend=false -input=false
  terraform -chdir="$example" validate
done
