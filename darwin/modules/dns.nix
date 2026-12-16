{ config, ... }:

let
  localConfig = "${config.users.users.${config.system.primaryUser}.home}/dev/dotfiles/config";
  splitDns = "${localConfig}/split-dns";
  warpExcludeHosts = "${localConfig}/warp-exclude-hosts";
in
{
  system.activationScripts.postActivation.text = ''
    ${config.services.tailscale.package}/bin/tailscale set --accept-dns=false \
      || echo "warning: tailscale set --accept-dns=false failed" >&2

    if [ -f ${splitDns} ]; then
      while read -r domain nameserver; do
        [ -n "$domain" ] || continue
        printf 'nameserver %s\n' "$nameserver" > "/etc/resolver/$domain"
      done < ${splitDns}
    fi

    if [ -f ${warpExcludeHosts} ]; then
      while read -r host; do
        [ -n "$host" ] || continue
        /usr/local/bin/warp-cli --accept-tos tunnel host add "$host" \
          || echo "warning: warp-cli tunnel host add $host failed" >&2
      done < ${warpExcludeHosts}
    fi
  '';
}
