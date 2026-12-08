# setup pam-gnupg to unlock GnuPG keys on login

if ! grep -q pam_gnupg /etc/pam.d/system-local-login; then
  echo 'auth     optional  pam_gnupg.so store-only' |
    sudo tee -a /etc/pam.d/system-local-login >/dev/null

  echo 'session  optional  pam_gnupg.so' |
    sudo tee -a /etc/pam.d/system-local-login >/dev/null
fi

# gnome-keyring stuff, needed for element
grep -q pam_gnome_keyring /etc/pam.d/login ||
  echo '-auth      optional     pam_gnome_keyring.so
-password  optional     pam_gnome_keyring.so    use_authtok
-session   optional     pam_gnome_keyring.so    auto_start' |
  sudo tee -a /etc/pam.d/login >/dev/null
