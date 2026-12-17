# Orbital Console — cosmetic shell setup only.
[[ $- == *i* ]] || return
[[ ${TERM:-dumb} != dumb ]] || return
PS1='\[\e[38;2;154;175;154m\]\u@\h\[\e[0m\]  \[\e[38;2;220;224;212m\]\w\[\e[0m\]\n\[\e[38;2;230;177;105m\]>\[\e[0m\] '
if [[ ${ORBITAL_GREETED_PID:-} != "$BASHPID" && -t 1 ]]; then
    if [[ -x "$HOME/.local/share/orbital-console/banner_card" ]]; then
        "$HOME/.local/share/orbital-console/banner_card"
    else
        printf '\n\033[38;2;230;177;105m  N O M A D\033[0m  \033[38;2;152;165;158m/  ORBITAL SYSTEMS\033[0m\n\n'
    fi
    ORBITAL_GREETED_PID=$BASHPID
fi
