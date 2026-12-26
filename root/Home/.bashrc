#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Created by `pipx` on 2026-10-20 14:59:04
export PATH="$PATH:/home/aerethium/.local/bin"
alias tdp1="sudo systemctl stop power-profiles-daemon && sudo ryzenadj --stapm-limit=1000 --fast-limit=1000 --slow-limit=1000"
alias tdp2="sudo systemctl stop power-profiles-daemon && sudo ryzenadj --stapm-limit=2000 --fast-limit=2000 --slow-limit=2000"
alias tdp4="sudo systemctl stop power-profiles-daemon && sudo ryzenadj --stapm-limit=4000 --fast-limit=4000 --slow-limit=4000"
alias tdp7="sudo systemctl stop power-profiles-daemon && sudo ryzenadj --stapm-limit=7000 --fast-limit=7000 --slow-limit=7000"
alias tdpreset="sudo ryzenadj --stapm-limit=28000 --fast-limit=64000 --slow-limit=28000 && sudo systemctl start power-profiles-daemon"

# log every command
unset HISTCONTROL
__cmdlog() { "$HOME/.local/bin/cmd-log" bash "$(HISTTIMEFORMAT= history 1 | sed '1s/^ *[0-9]*[* ] //')"; }
PS0='$(__cmdlog)'
