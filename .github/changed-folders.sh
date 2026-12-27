#!/bin/bash
# Prints the Terraform folders that changed
# Usage: bash .github/changed-folders.sh <commit to compare with>
set -e

changed_files=$(git diff --name-only "$1" HEAD)

for folder in $(find resources -name backend.tf -exec dirname {} \;); do
  # Print the folder if its files changed, or if a shared module changed
  if grep -q -e "^$folder/" -e "^modules/" <<< "$changed_files"; then
    echo "$folder"
  fi
done | jq -Rnc '[inputs]' # turn the lines into a list for GitHub
