#!/usr/bin/env bash
# Run in a dedicated LineageOS 15.1 checkout.
set -euo pipefail
dir=$(cd "$(dirname "$0")/../patches" && pwd)
case ${1:---check} in --check|--apply|--verify) ;; *) echo "Expected --check, --apply or --verify" >&2; exit 2;; esac
pending=()
for patch in "$dir"/*.patch "$dir"/*.diff; do
    key=${patch##*/}
    key=${key#gtel-}
    key=${key%.*}
    project=${key//_/\/}
    if git -C "$project" apply -R --check "$patch" 2>/dev/null; then
        echo "Present ${patch##*/}"
    else
        git -C "$project" apply --check "$patch"
        echo "Ready   ${patch##*/}"
        pending+=("$project" "$patch")
    fi
done
if [[ ${1:---check} == --verify && ${#pending[@]} -gt 0 ]]; then
    echo "Missing patches. Run $0 --apply from the Android root." >&2
    exit 1
fi
if [[ ${1:---check} == --apply ]]; then
    for ((i=0;i<${#pending[@]};i+=2)); do
        git -C "${pending[i]}" apply "${pending[i+1]}"
    done
fi
