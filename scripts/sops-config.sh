# write .sops.yaml (generated from hosts/*/meta.nix and mesh/access.nix) and
# re-key every secrets file that has a rule
#
#   nix run .#sops-config
#
# re-keying needs to decrypt a file, so files this machine can't read are
# reported at the end together with a command to re-key them elsewhere.

cd "$(git rev-parse --show-toplevel)"

if cmp -s "$SOPS_CONFIG" .sops.yaml; then
  echo ".sops.yaml is up to date"
else
  install -m 644 "$SOPS_CONFIG" .sops.yaml
  echo ".sops.yaml written"
fi

failed=()
mapfile -t files < <(grep -o 'secrets/[^$]*' .sops.yaml)
for file in "${files[@]}"; do
  [ -f "$file" ] || continue
  if output=$(sops updatekeys -y "$file" 2>&1); then
    if grep -q "already up to date" <<< "$output"; then
      echo "  $file: up to date"
    else
      echo "  $file: re-keyed"
    fi
  else
    echo "  $file: FAILED, this machine can't decrypt it"
    failed+=("$file")
  fi
done

if [ ${#failed[@]} -gt 0 ]; then
  echo
  echo "re-key these on a machine that can decrypt them, or borrow the host's key over ssh:"
  for file in "${failed[@]}"; do
    host=$(basename "$file" .yaml)
    echo "  SOPS_AGE_KEY_CMD=\"ssh $host cat .config/sops/age/keys.txt\" sops updatekeys -y $file"
  done
  exit 1
fi
