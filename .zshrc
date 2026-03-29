# https://gitlab.com/kalilinux/packages/kali-defaults/-/blob/kali/2025.4.1/etc/skel/.zshrc
# ~/.zshrc file for zsh interactive shells.
# see /usr/share/doc/zsh/examples/zshrc for examples

# ============================================================================
# SHELL OPTIONS
# ============================================================================

setopt autocd              # change directory just by typing its name
#setopt correct            # auto correct mistakes
setopt interactivecomments # allow comments in interactive mode
setopt magicequalsubst     # enable filename expansion for arguments of the form 'anything=expression'
setopt nonomatch           # hide error message if there is no match for the pattern
setopt notify              # report the status of background jobs immediately
setopt numericglobsort     # sort filenames numerically when it makes sense
setopt promptsubst         # enable command substitution in prompt

# ============================================================================
# XDG BASE DIRECTORY SPECIFICATION
# ============================================================================

# XDG Base Directory variables
# reference: https://specifications.freedesktop.org/basedir-spec/latest/
# discussion: https://www.reddit.com/r/linux/comments/167kzg3/why_not_export_xdg_variables/
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# ============================================================================
# HISTORY
# ============================================================================

# History configurations
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=10000
setopt append_history
setopt extended_history
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_verify            # show command with history expansion to user before running it
setopt inc_append_history
unsetopt share_history         # do not share command history data

# # force zsh to show the complete history
# alias history="history 0"

# ============================================================================
# EDITING BEHAVIOR
# ============================================================================

# Word characters configuration
WORDCHARS=${WORDCHARS//\/} # Don't consider certain characters part of the word
# WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'

# # hide EOL sign ('%')
# PROMPT_EOL_MARK=""

# configure word style
autoload -Uz select-word-style
select-word-style normal
zle -N select-word-style
bindkey '^Xw' select-word-style

# inspired by: https://www.zsh.org/mla/workers/2011/msg00873.html
beginning-or-end-of-buffer() {
  local hno=$HISTNO
  if [[ ( "${LBUFFER[-1]}" == $'\n' && "${WIDGET}" == beginning-of* )\
     || ( "${RBUFFER[1]}" == $'\n' && "${WIDGET}" == end-of* ) ]]; then
    zle .${WIDGET:s/buffer/buffer-or-history/} "$@"
    # true
  else
    zle .${WIDGET:s/buffer/line/} "$@"
    if (( HISTNO != hno )); then
      zle .${WIDGET:s/buffer/buffer-or-history/} "$@"
    fi
  fi
}
zle -N beginning-of-buffer beginning-or-end-of-buffer
zle -N end-of-buffer beginning-or-end-of-buffer

# ============================================================================
# KEY BINDINGS
# ============================================================================

# configure key keybindings
bindkey -e                                        # emacs key bindings
bindkey ' ' magic-space                           # do history expansion on space
bindkey '^?' backward-delete-char                 # backspace
bindkey '^H' backward-delete-word                 # ctrl + backspace
bindkey '^[[3~' delete-char-or-list               # delete
bindkey '^[[3;5~' delete-word                     # ctrl + delete
bindkey '^[[A' up-line-or-history                 # up
bindkey '^[[B' down-line-or-history               # down
bindkey '^[[C' forward-char                       # right
bindkey '^[[D' backward-char                      # left
bindkey '^[[1;5C' forward-word                    # ctrl + right
bindkey '^[[1;5D' backward-word                   # ctrl + left
# bindkey '^[[5~' beginning-of-buffer-or-history    # pageup
bindkey '^[[5~' beginning-of-buffer               # pageup
# bindkey '^[[6~' end-of-buffer-or-history          # pagedown
bindkey '^[[6~' end-of-buffer                     # pagedown
bindkey '^[[H' beginning-of-line                  # home
bindkey '^[[F' end-of-line                        # end
bindkey '^[[Z' undo                               # shift + tab

# ============================================================================
# BASIC COMPLETION
# ============================================================================

# enable completion features
autoload -Uz compinit
compinit -d ~/.cache/zcompdump
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' rehash true
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

# ============================================================================
# PROMPT AND TITLE
# ============================================================================

# configure `time` format
TIMEFMT=$'\nreal\t%E\nuser\t%U\nsys\t%S\ncpu\t%P'

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the current chroot if one is exposed by the system
if [ -z "${shell_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    shell_chroot=$(< /etc/debian_chroot)
fi

# enable git vcs info
autoload -Uz vcs_info
precmd_functions+=(vcs_info)
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
# zstyle ':vcs_info:git:*' unstagedstr '%F{red}U%F{reset}'
# zstyle ':vcs_info:git:*' stagedstr '%F{green}S%F{reset}'
zstyle ':vcs_info:git:*' formats '%b'
zstyle ':vcs_info:git:*' actionformats '%b|%a'

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# # uncomment for a colored prompt, if the terminal has the capability; turned
# # off by default to not distract the user: the focus in a terminal window
# # should be on the output of commands, not on the prompt
# force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        # We have color support; assume it's compliant with Ecma-48
        # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
        # a case would tend to support setf rather than setaf.)
        color_prompt=yes
    else
        color_prompt=
    fi
fi

# Colors and formatting
_prompt_color_primary='%F{%(#.blue.green)}'      # green for user, blue for root
_prompt_color_secondary='%F{%(#.red.blue)}'      # blue for user, red for root
_prompt_color_reset='%F{reset}'

configure_prompt() {
    prompt_symbol=@

    case "$PROMPT_ALTERNATIVE" in
        twoline)
            PROMPT=$'${_prompt_color_primary}┌──'
            PROMPT+=$'${_prompt_env_prefix}'
            PROMPT+=$'(%B${_prompt_color_secondary}%n'$prompt_symbol$'%m%b${_prompt_color_primary})-'
            PROMPT+=$'${vcs_info_msg_0_:+[${_prompt_color_reset}$vcs_info_msg_0_${_prompt_color_primary}]}' # display vcs_info
            PROMPT+=$'[%B${_prompt_color_reset}${_prompt_path_short}${_prompt_color_primary}%b]'
            PROMPT+=$'${_prompt_exit_status}${_prompt_jobs}\n'
            PROMPT+=$'└─%B%(#.%F{red}#.%F{blue}$)%b${_prompt_color_reset} '
    	    RPROMPT=
            ;;
        oneline)
            PROMPT=$'${_prompt_env_prefix_simple}%B${_prompt_color_secondary}%n@%m%b${_prompt_color_reset}:%B%F{%(#.blue.green)}%~%b${_prompt_color_reset}%(#.#.$) '
            RPROMPT=
            ;;
        backtrack)
            PROMPT=$'${_prompt_env_prefix_simple}%B%F{red}%n@%m%b${_prompt_color_reset}:%B%F{blue}%~%b${_prompt_color_reset}%(#.#.$) '
            RPROMPT=
            ;;
    esac
    unset prompt_symbol
}

# The following block is surrounded by two delimiters.
# These delimiters must not be modified. Thanks.
# START KALI CONFIG VARIABLES
PROMPT_ALTERNATIVE=twoline
NEWLINE_BEFORE_PROMPT=yes
# STOP KALI CONFIG VARIABLES

if [ "$color_prompt" = yes ]; then
    # override default virtualenv indicator in prompt
    VIRTUAL_ENV_DISABLE_PROMPT=1
    # also disable conda default prompt
    CONDA_CHANGEPS1=false

    configure_prompt
else
    PROMPT='${shell_chroot:+($shell_chroot)}${CONDA_DEFAULT_ENV:+($CONDA_DEFAULT_ENV)}%n@%m:%~%(#.#.$) '
fi
unset color_prompt force_color_prompt

toggle_oneline_prompt(){
    if [ "$PROMPT_ALTERNATIVE" = oneline ]; then
        PROMPT_ALTERNATIVE=twoline
    else
        PROMPT_ALTERNATIVE=oneline
    fi
    configure_prompt
    zle reset-prompt
}
zle -N toggle_oneline_prompt
bindkey ^P toggle_oneline_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty)
    TERM_TITLE=$'\e]0;${_prompt_env_prefix_simple}%n@%m: %~\a'
    ;;
*)
    ;;
esac

precmd() {
    # Dynamically update environment indicators for prompt
    # These are recalculated on every prompt to reflect current environment state
    _prompt_chroot="${shell_chroot:+($shell_chroot)}"
    _prompt_conda="${CONDA_DEFAULT_ENV:+($CONDA_DEFAULT_ENV)}"
    _prompt_venv="${VIRTUAL_ENV:+(${VIRTUAL_ENV_PROMPT:-$(basename $VIRTUAL_ENV)})}"

    # Build composite environment prefixes from components
    _prompt_env_prefix="${_prompt_chroot:+${_prompt_chroot}─}${_prompt_conda:+${_prompt_conda}─}${_prompt_venv:+${_prompt_venv}─}"
    _prompt_env_prefix_simple="${_prompt_chroot}${_prompt_conda}${_prompt_venv}"

    _prompt_path_short='%(6~.%-1~/…/%4~.%5~)'        # shorten path if > 5 components
    _prompt_exit_status='%(?.. [%F{reset}%? %F{red}%BX%b%F{%(#.blue.green)}])'
    _prompt_jobs='%(1j. [%F{reset}%j %F{yellow}%BJ%b%F{reset}%F{%(#.blue.green)}].)'

    # Print the previously configured title
    print -Pnr -- "$TERM_TITLE"

    # Print a new line before the prompt, but only if it is not the first line
    if [ "$NEWLINE_BEFORE_PROMPT" = yes ]; then
        if [ -z "$_NEW_LINE_BEFORE_PROMPT" ]; then
            _NEW_LINE_BEFORE_PROMPT=1
        else
            print ""
        fi
    fi
}

# ============================================================================
# COLORS
# ============================================================================

# enable color support of ls, less and man, and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    export LS_COLORS="$LS_COLORS:ow=30;44:" # fix ls color for folders with 777 permissions

    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
    alias diff='diff --color=auto'
    alias ip='ip --color=auto'

    export LESS_TERMCAP_mb=$'\E[1;31m'     # begin blink
    export LESS_TERMCAP_md=$'\E[1;36m'     # begin bold
    export LESS_TERMCAP_me=$'\E[0m'        # reset bold/blink
    export LESS_TERMCAP_so=$'\E[01;33m'    # begin reverse video
    export LESS_TERMCAP_se=$'\E[0m'        # reset reverse video
    export LESS_TERMCAP_us=$'\E[1;32m'     # begin underline
    export LESS_TERMCAP_ue=$'\E[0m'        # reset underline

    # Take advantage of $LS_COLORS for completion as well
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
    zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
fi

# ============================================================================
# PLUGINS
# ============================================================================

# enable auto-suggestions based on the history
if [ -f "$XDG_DATA_HOME/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
    . "$XDG_DATA_HOME/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
    # change suggestion color
    # ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#999'
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
fi

# enable command-not-found integration if the distro provides it
for command_not_found_script in \
    /etc/zsh_command_not_found \
    /usr/share/doc/pkgfile/command-not-found.zsh
do
    if [ -f "$command_not_found_script" ]; then
        . "$command_not_found_script"
        break
    fi
done
unset command_not_found_script

# enable syntax-highlighting
# this better be sourced at the very end to work properly
# see https://github.com/zsh-users/zsh-syntax-highlighting/blob/0.8.0/README.md#why-must-zsh-syntax-highlightingzsh-be-sourced-at-the-end-of-the-zshrc-file
if [ -f "$XDG_DATA_HOME/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
    . "$XDG_DATA_HOME/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
    ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)
    ZSH_HIGHLIGHT_STYLES[default]=none
    # ZSH_HIGHLIGHT_STYLES[unknown-token]=fg=white,underline # white foreground contradict to light theme
    ZSH_HIGHLIGHT_STYLES[reserved-word]=fg=cyan,bold
    ZSH_HIGHLIGHT_STYLES[suffix-alias]=fg=green,underline
    ZSH_HIGHLIGHT_STYLES[global-alias]=fg=green,bold
    ZSH_HIGHLIGHT_STYLES[precommand]=fg=green,underline
    ZSH_HIGHLIGHT_STYLES[commandseparator]=fg=blue,bold
    ZSH_HIGHLIGHT_STYLES[autodirectory]=fg=green,underline
    ZSH_HIGHLIGHT_STYLES[path]=bold
    ZSH_HIGHLIGHT_STYLES[path_pathseparator]=
    ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]=
    ZSH_HIGHLIGHT_STYLES[globbing]=fg=blue,bold
    ZSH_HIGHLIGHT_STYLES[history-expansion]=fg=blue,bold
    ZSH_HIGHLIGHT_STYLES[command-substitution]=none
    ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]=fg=magenta,bold
    ZSH_HIGHLIGHT_STYLES[process-substitution]=none
    ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]=fg=magenta,bold
    ZSH_HIGHLIGHT_STYLES[single-hyphen-option]=fg=green
    ZSH_HIGHLIGHT_STYLES[double-hyphen-option]=fg=green
    ZSH_HIGHLIGHT_STYLES[back-quoted-argument]=none
    ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]=fg=blue,bold
    ZSH_HIGHLIGHT_STYLES[single-quoted-argument]=fg=yellow
    ZSH_HIGHLIGHT_STYLES[double-quoted-argument]=fg=yellow
    ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]=fg=yellow
    ZSH_HIGHLIGHT_STYLES[rc-quote]=fg=magenta
    ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]=fg=magenta,bold
    ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]=fg=magenta,bold
    ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]=fg=magenta,bold
    ZSH_HIGHLIGHT_STYLES[assign]=none
    ZSH_HIGHLIGHT_STYLES[redirection]=fg=blue,bold
    ZSH_HIGHLIGHT_STYLES[comment]=fg=black,bold
    ZSH_HIGHLIGHT_STYLES[named-fd]=none
    ZSH_HIGHLIGHT_STYLES[numeric-fd]=none
    ZSH_HIGHLIGHT_STYLES[arg0]=fg=cyan
    ZSH_HIGHLIGHT_STYLES[bracket-error]=fg=red,bold
    ZSH_HIGHLIGHT_STYLES[bracket-level-1]=fg=blue,bold
    ZSH_HIGHLIGHT_STYLES[bracket-level-2]=fg=green,bold
    ZSH_HIGHLIGHT_STYLES[bracket-level-3]=fg=magenta,bold
    ZSH_HIGHLIGHT_STYLES[bracket-level-4]=fg=yellow,bold
    ZSH_HIGHLIGHT_STYLES[bracket-level-5]=fg=cyan,bold
    ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]=standout
fi

# ============================================================================
# ENVIRONMENT, ALIAS AND PATH
# ============================================================================

# some more ls aliases
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias path='echo $PATH'

# PATH configuration
export PATH="$HOME/.local/bin${PATH:+:${PATH}}"

# fzf configuration (using XDG standard paths)
[ -f "$XDG_CONFIG_HOME/fzf/fzf.zsh" ] && source "$XDG_CONFIG_HOME/fzf/fzf.zsh"

# vscode-server
alias coda="${VSCODE_GIT_ASKPASS_NODE%/*}/bin/remote-cli/code"

# refresh history
alias hr='fc -RI'

# ============================================================================
# LOCAL CONFIGURATION
# ============================================================================

# Source local configuration file
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# Source all configuration files in .zsh.d directory
if [ -d "$HOME/.zsh.d" ]; then
    for config in "$HOME/.zsh.d"/*.zsh(N); do
        source "$config"
    done
fi

# ============================================================================
# FINALIZATION
# ============================================================================

# this deduplicates $PATH, only the first occurrence is reserved
# better be sourced at the very end
typeset -U path
