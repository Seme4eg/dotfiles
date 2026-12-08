# prevent steam to create yet another file in my home dir
grep -qs '^cookie-file' /etc/pulse/client.conf ||
  echo 'cookie-file = ~/.config/pulse/cookie' |
  sudo tee -a /etc/pulse/client.conf >/dev/null
