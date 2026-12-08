# add a new nixos host to the mesh and install it with nixos-anywhere
#
#   nix run .#add-host -- [--admin] <name> <installer-ip> [syncthing-role]
#
# --admin: add the host to the admins in mesh/access.nix (ssh into every server,
# decrypt every sops file). needs to run on an admin machine.
#
# syncthing-role: a role list in mesh/services.nix (homes, servers, ...) or "none"
# for hosts without syncthing. the syncthing identity is created either way, so
# joining later only needs sync-id in meta.nix and the role in mesh/services.nix.
#
# expects hosts/<name>/{meta.nix,configuration.nix,disks.nix} and a target booted
# into the nixos installer. every step can be re-run: finished steps are skipped.
# private keys live in $XDG_RUNTIME_DIR/add-host-<name> until the install succeeded.

admin=false
if [ "${1:-}" = --admin ]; then
  admin=true
  shift
fi

if [ $# -lt 2 ]; then
  echo "usage: add-host [--admin] <name> <installer-ip> [syncthing-role|none (default: homes)]" >&2
  exit 1
fi

name=$1
ip=$2
role=${3:-homes}
home=${HOST_USER:-marci} # marci.host.user of the new host
target="root@$ip"

repo=$(git rev-parse --show-toplevel)
cd "$repo"
host="hosts/$name"
state="${XDG_RUNTIME_DIR:-/tmp}/add-host-$name"
files="$state/files"
ssh_opts=(-o UserKnownHostsFile="$state/known_hosts" -o StrictHostKeyChecking=accept-new)

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
# shellcheck disable=SC2029 # arguments are meant to be expanded locally
remote() { ssh "${ssh_opts[@]}" "$target" "$@"; }

# insert a line before the last closing brace of a nix attrset file
insert_before_last_brace() {
  awk -v line="$2" '
    { lines[NR] = $0; if ($0 ~ /^}/) last = NR }
    END { for (i = 1; i <= NR; i++) { if (i == last) print line; print lines[i] } }
  ' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

################################################################################
# PREFLIGHT
################################################################################

step "preflight"
for f in meta.nix configuration.nix disks.nix; do
  [ -f "$host/$f" ] || die "$host/$f is missing, create the host first"
done
if grep -q GITCRYPT private/default.nix; then
  die "private/ is still encrypted, run git-crypt unlock"
fi
grep -q "private.ssh-keys.$name" "$host/meta.nix" || die "$host/meta.nix has no public-key = private.ssh-keys.$name"
grep -q "private.age-keys.$name" "$host/meta.nix" || die "$host/meta.nix has no age-key = private.age-keys.$name"
if [ "$role" != none ]; then
  grep -q "private.sync-ids.$name" "$host/meta.nix" || die "$host/meta.nix has no sync-id = private.sync-ids.$name"
  [ "$(grep -cE "^\s*$role = \[" mesh/services.nix)" = 1 ] || die "role '$role' not found exactly once in mesh/services.nix"
fi
if $admin; then
  [ "$(grep -cE "^\s*admins = \[" mesh/access.nix)" = 1 ] || die "admins list not found exactly once in mesh/access.nix"
fi
mkdir -p "$state"
chmod 700 "$state"
info "state dir: $state"

################################################################################
# SSH ACCESS
################################################################################

step "ssh access to $target"
if ssh "${ssh_opts[@]}" -o BatchMode=yes "$target" true 2>/dev/null; then
  info "key login works"
else
  info "copying your ssh key, type the installer password:"
  ssh-copy-id "${ssh_opts[@]}" "$target"
  ssh "${ssh_opts[@]}" -o BatchMode=yes "$target" true || die "key login still fails"
fi

################################################################################
# HARDWARE CONFIGURATION
################################################################################

step "hardware-configuration.nix"
if [ -f "$host/hardware-configuration.nix" ]; then
  info "exists, skipping (delete it to regenerate)"
else
  remote sudo nixos-generate-config --no-filesystems --show-hardware-config > "$host/hardware-configuration.nix.tmp"
  mv "$host/hardware-configuration.nix.tmp" "$host/hardware-configuration.nix"
  info "written"
fi

################################################################################
# DISK
################################################################################

step "disk"
if grep -q '/dev/disk/by-id/xxx' "$host/disks.nix"; then
  remote lsblk -d -e 7,11 -o NAME,SIZE,MODEL
  mapfile -t disks < <(remote ls /dev/disk/by-id | grep -v -- '-part[0-9]*$')
  [ ${#disks[@]} -gt 0 ] || die "no disks found on $target"
  echo "which disk should be WIPED and used for $name?"
  select disk in "${disks[@]}"; do [ -n "$disk" ] && break; done
  sed -i "s|/dev/disk/by-id/xxx|/dev/disk/by-id/$disk|" "$host/disks.nix"
fi
info "$(grep -o '/dev/disk/by-id/[^"]*' "$host/disks.nix")"

################################################################################
# KEYS
################################################################################

step "keys"
ssh_key="$files/home/$home/.ssh/id_ed25519"
age_key="$files/home/$home/.config/sops/age/keys.txt"
if [ -f "$ssh_key" ] && [ -f "$age_key" ] && [ -f "$state/syncthing/key.pem" ]; then
  info "reusing keys from $state"
else
  if grep -qE "^\s*$name = " private/ssh-keys.nix private/syncthing-ids.nix private/age-keys.nix; then
    die "$name is already in private/, but its private keys are not in $state. remove its entries from private/ to start over"
  fi
  mkdir -p "$(dirname "$ssh_key")" "$(dirname "$age_key")"
  chmod 700 "$(dirname "$ssh_key")"
  ssh-keygen -q -t ed25519 -N "" -C "$name" -f "$ssh_key"
  age-keygen -o "$age_key" 2>/dev/null
  chmod 600 "$age_key"
  syncthing generate --home "$state/syncthing" >/dev/null 2>&1
  info "generated ssh, age and syncthing keys"
fi
ssh_pub=$(cat "$ssh_key.pub")
age_pub=$(age-keygen -y "$age_key")
sync_id=$(syncthing device-id --home "$state/syncthing")
info "ssh:       $ssh_pub"
info "age:       $age_pub"
info "syncthing: $sync_id"

################################################################################
# REGISTER IN THE REPO
################################################################################

step "register $name in the repo"

if ! grep -qE "^\s*$name = " private/ssh-keys.nix; then
  insert_before_last_brace private/ssh-keys.nix "  $name = \"$ssh_pub\";"
  info "private/ssh-keys.nix"
fi

if ! grep -qE "^\s*$name = " private/syncthing-ids.nix; then
  insert_before_last_brace private/syncthing-ids.nix "  $name = \"$sync_id\";"
  info "private/syncthing-ids.nix"
fi

if ! grep -qE "^\s*$name = " private/age-keys.nix; then
  insert_before_last_brace private/age-keys.nix "  $name = \"$age_pub\";"
  info "private/age-keys.nix"
fi

if [ "$role" != none ] && ! grep -E "^\s*$role = \[" mesh/services.nix | grep -q "\"$name\""; then
  sed -i -E "/^\s*$role = \[/ s/ \];/ \"$name\" ];/" mesh/services.nix
  info "mesh/services.nix: added to syncthing $role"
fi

if $admin && ! grep -E "^\s*admins = \[" mesh/access.nix | grep -q "\"$name\""; then
  sed -i -E "/^\s*admins = \[/ s/ \];/ \"$name\" ];/" mesh/access.nix
  info "mesh/access.nix: added to admins"
fi

git add "$host"

# .sops.yaml now has a rule for secrets/<name>.yaml, shared.yaml (and as admin every file) is re-keyed
nix run "$repo#sops-config" || die "re-keying failed, see above. fix it and run add-host again"

if [ ! -f "secrets/$name.yaml" ]; then
  {
    echo "syncthing-key: |"
    sed 's/^/  /' "$state/syncthing/key.pem"
    echo "syncthing-cert: |"
    sed 's/^/  /' "$state/syncthing/cert.pem"
  } | sops encrypt --filename-override "secrets/$name.yaml" > "secrets/$name.yaml.tmp"
  mv "secrets/$name.yaml.tmp" "secrets/$name.yaml"
  info "secrets/$name.yaml"
fi

git add "secrets/$name.yaml"

################################################################################
# BUILD
################################################################################

step "build $name"
nix build --no-link ".#nixosConfigurations.$name.config.system.build.toplevel"
info "builds"

################################################################################
# INSTALL
################################################################################

step "install"
disk=$(grep -o '/dev/disk/by-id/[^"]*' "$host/disks.nix")
echo "this WIPES $disk on $ip."
read -rp "type '$name' to continue: " answer
[ "$answer" = "$name" ] || die "aborted"

while true; do
  read -rsp "password for $home on $name: " password; echo
  read -rsp "repeat: " password2; echo
  [ -n "$password" ] && [ "$password" = "$password2" ] && break
  echo "passwords are empty or don't match, again"
done
hash=$(printf '%s' "$password" | mkpasswd -m yescrypt --stdin)
unset password password2

nix run github:nix-community/nixos-anywhere -- \
  --flake ".#$name" \
  --target-host "$target" \
  --extra-files "$files" \
  --phases disko,install \
  --ssh-option "UserKnownHostsFile=$state/known_hosts" \
  --ssh-option StrictHostKeyChecking=accept-new

step "set password and home ownership"
remote mountpoint -q /mnt || die "/mnt is not mounted on $target anymore"
printf '%s:%s\n' "$home" "$hash" | remote sudo nixos-enter --root /mnt -c "'chpasswd -e && chown -R $home:users /home/$home'"
info "done"

step "reboot"
remote sudo reboot || true
rm -rf "$state"
info "deleted the local copies of the private keys ($state)"

cat <<EOF

$name is installed. still to do:
  1. git commit (private/, .sops.yaml, secrets/, mesh/, $host)
  2. deploy the other hosts so they know $name (syncthing devices$($admin && echo ", ssh keys on the servers"))
  3. on $name: sudo tailscale up
EOF
