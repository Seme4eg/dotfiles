. $ZDOTDIR/config.zsh

# Install & source grml-zsh-config
# --> https://grml.org/zsh/grml-zsh-refcard.pdf
if [[ ! -f $ZDOTDIR/.grmlrc ]]; then
  echo "Fetching grml"
  wget -O $ZDOTDIR/.grmlrc https://git.grml.org/f/grml-etc-core/etc/zsh/zshrc
fi
. $ZDOTDIR/.grmlrc

###############################################################################
#                  Antidote (https://getantidote.github.io/)                  #
###############################################################################

# run 'antidote update' to update plugins

# NOTE ANTIDOTE_DIR is forward-declared in modules/home/shell-zsh.nix
[[ -e ~/.config/zsh/.antidote ]] ||
  git clone https://github.com/mattmc3/antidote.git $ZDOTDIR/.antidote
. $ZDOTDIR/.antidote/antidote.zsh
antidote load $ZDOTDIR/plugins

###############################################################################
#                              End Antidote setup                             #
###############################################################################

###############################################################################
#                                   vi mode                                   #
###############################################################################

# Use vim keys in tab complete menu:
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history

# https://github.com/jeffreytse/zsh-vi-mode
# Always starting with insert mode for each command line
ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT # <- gets defined only after zvm sourcing

zvm_vi_yank() {
  zvm_yank
  echo ${CUTBUFFER} | wl-copy
  zvm_exit_visual_mode
}

###############################################################################
#                                   Utility                                   #
###############################################################################

# NOTE: to get keys for defining binding: /usr/bin/cat -v , sir

bindkey '^p' history-substring-search-up
bindkey '^n' history-substring-search-down

fcd() {
  cd "$(find . -type d -maxdepth 7 -not -path '*steam*' -not -path '*Steam*' -not -path '*.git/*' 2>/dev/null | fzf -i)"
}
# ^o doesn't work in foot, cuz idk. In foot use ^O. Alacritty ok
bindkey -s '^O' 'fcd^M' # ^u in the beginning?

export ZSH_AUTOSUGGEST_STRATEGY=(completion history)
export ZSH_AUTOSUGGEST_HIGLIGHT_STYLE="fg=5"
bindkey '^ ' autosuggest-accept

# NOTE: don't bind to '^_' (Ctrl + /) as it conflicts with many bindings in
# emacs vterm for some reason
# going for just 'alt + h' will make it so when you press escape sequence in
# terminal and then press 'h' it will trigger that command as well
bindkey '^[^H' fzf-history-widget # alt + ctrl + h

# just to stop randomly turning off my laptop when searching for 'off' word in history
poweroff() {
  if read -q "?Power off $HOST? [y/N] "; then
    echo
    command poweroff "$@"
  else
    echo
  fi
}

# --- fzf-tab ---
# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# preview directory's content with eza when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:*' fzf-bindings 'ctrl-j:down' 'ctrl-k:up'

eval "$(zoxide init zsh)" # z / zi[nteractive] (using fzf if u have it)

# --- Sourcing ---
for file in "$ZDOTDIR"/{aliases,modules}/*.zsh(N); do source "$file"; done
source "${ZDOTDIR}"/ffmpeg # ffmpeg postprocessing functions for my audios

# i have cat aliased to 'bat' so i need to call cat directly
(/usr/bin/sed 's/\x1b]4;256;#[0-9a-fA-F]*\x1b\\//' ~/.cache/wal/sequences &) # pywal; foot rejects index 256

eval "$(direnv hook zsh)"

# For Fooocus
[ -f /opt/miniconda3/etc/profile.d/conda.sh ] && source /opt/miniconda3/etc/profile.d/conda.sh

# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh.
[[ ! -f $ZDOTDIR/.p10k.zsh ]] || source $ZDOTDIR/.p10k.zsh

unset -f trans # grmlrc function that conflicts with 'translate-shell' package
