#!/usr/bin/sh

set -e

FIRST_RUN_MODE=~/.local/state/first-run.mode

if [ -f "$FIRST_RUN_MODE" ]; then
  # temporary sudo rule goes away even if a step fails
  trap 'sudo rm -f /etc/sudoers.d/first-run' EXIT

  bash $DOTFILES_PATH/install/first-run/cleanhome.sh
  bash $DOTFILES_PATH/install/first-run/mpd.sh
  bash $DOTFILES_PATH/install/first-run/mpv.sh
  bash $DOTFILES_PATH/install/first-run/cleanup-reboot-sudoers.sh
  bash $DOTFILES_PATH/install/first-run/firewall.sh

  # XXX:
  # bash "$OMARCHY_PATH/install/first-run/dns-resolver.sh"

  # marker last, so a failed run is retried on next login
  rm -f "$FIRST_RUN_MODE"
fi
