# install network manager captive portal dispatcher script, pinned commit.
# Via temp file so a failed download keeps the installed script intact.
tmp=$(mktemp)
wget --output-document "$tmp" \
  'https://raw.githubusercontent.com/Seme4eg/captive-portal-sh/26e0ec6bbaa543c274416163d112a684a989e1ad/90-open_captive_portal'
sudo install -m755 "$tmp" /etc/NetworkManager/dispatcher.d/90-open_captive_portal
rm -f "$tmp"
