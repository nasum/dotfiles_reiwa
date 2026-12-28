# plugin (zplug本体はsetup.shでインストールする)
if [[ -f ~/.zplug/init.zsh ]]; then
  source ~/.zplug/init.zsh

  # 版はコミットIDで固定する。更新は update-plugins.sh で行う
  zplug "zplug/zplug", at:3ed49f859ce185dcf8f7bc8b14445f9cd5ed2963, hook-build:'zplug --self-manage'

  zplug "zsh-users/zsh-autosuggestions", at:ae315ded4dba10685dbbafbfa2ff3c1aefeb490d
  zplug "mollifier/cd-gitroot", at:a1d59511eba2b99935635b2efef00f8d2363aecd
  zplug "zsh-users/zsh-history-substring-search", at:0f80b8eb3368b46e5e573c1d91ae69eb095db3fb
  zplug "zsh-users/zsh-completions", at:8def5f15835f294ec6a1bf220fb330efddbe2575
  zplug "mollifier/anyframe", at:598675303044df8e9d04722f3adff4f63a238922
  zplug "agkozak/zsh-z", at:a00ea49ff1e11637c479697beafd8514c1720579

  # Install plugins if there are plugins that have not been installed
  if ! zplug check --verbose; then
    printf "Install? [y/N]: "
    if read -q; then
      echo; zplug install
    fi
  fi

  # Then, source plugins and add commands to $PATH (compinitもここで実行される)
  zplug load
else
  echo "zplug is not installed. Run setup.sh"
  autoload -Uz compinit
  compinit
fi

# export
#export LANGUAGE="ja_JP.UTF-8"
#export LANG="${LANGUAGE}"
#export LC_ALL="${LANGUAGE}"
export EDITOR="emacs"
#export EDITOR='emacsclient -a "" -t'
export GOPATH=$HOME
export DENO_INSTALL="$HOME/.deno"

## 重複を除き、存在するディレクトリだけをPATHに追加する
typeset -U path PATH
path=(
  $HOME/.local/bin(N-/)
  $DENO_INSTALL/bin(N-/)
  $HOME/.cargo/bin(N-/)
  $GOPATH/bin(N-/)
  $path
)

## history
export HISTFILE=${HOME}/.zsh_history
export HISTSIZE=100000
export SAVEHIST=100000

### 重複を記録しない
setopt hist_ignore_dups

### 開始と終了を記録
setopt EXTENDED_HISTORY

### 複数のシェルで履歴を共有する
setopt share_history

# zsh setting
## prompt colors
autoload -Uz colors
colors

## emacs keybind
bindkey -e

## no cd
setopt auto_cd

## fix typo
setopt correct

setopt hist_expand

setopt auto_param_keys

setopt auto_param_slash

setopt mark_dirs

setopt list_types

autoload -Uz vcs_info

# anyframe
bindkey '^R' anyframe-widget-execute-history
bindkey '^]' anyframe-widget-cd-ghq-repository

# alias
alias ls="ls --color=auto"
alias ll='ls -ltr'
alias la="ls -lhAF --color=auto"
alias gr="cd-gitroot"
alias E='emacsclient -a "" -t'
alias ekill='emacsclient -e "(kill-emacs)"'
# prompt
zstyle ':vcs_info:*' formats '(%s)[%b]'
zstyle ':vcs_info:*' actionformats '(%s)[%b|%a]'
precmd () { vcs_info }
setopt prompt_subst

PROMPT="%{${fg[yellow]}%}%~%{${reset_color}%}
%{${fg[green]}%}[%n]@[%m]$ %{${reset_color}%}"

RPROMPT="%{${fg[blue]}%}[%* %D]%{${reset_color}%}"
RPROMPT='%{${fg[yellow]}%}${vcs_info_msg_0_}%{${reset_color}%}'$RPROMPT

echo "Start Zsh"

(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

(( $+commands[hub] )) && function git(){hub "$@"}

[ -f ~/.zshrc_`uname`  ] && . ~/.zshrc_`uname`

# このマシンだけの設定や秘密情報(リポジトリでは管理しない)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
true
