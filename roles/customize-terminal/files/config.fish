
### Aliases ###

# Apt package manager #

alias maj="sudo apt update && sudo apt upgrade && sudo apt autoremove --purge"
alias search="sudo apt search"
alias get="sudo apt install"
alias clean="sudo apt autoremove --purge"

# Tmux #

alias t="tmux new -s"
alias ta="tmux attach -t"
alias tls="tmux ls"

## General ## 

alias cf="nvim ~/.config/fish/config.fish"
alias ck="nvim ~/.config/kitty/kitty.conf"
alias py="python3"
alias ppy="sudo python3"


### Prompt Personalisé ###

# IP locale
function get_ip
    # Priorité à l'IP du VPN
    if ip -4 addr show dev tun0 2>/dev/null | grep -q 'inet '
        ip -4 -o addr show dev tun0 | awk '{split($4, a, "/"); print a[1]; exit}'
        return
    end

    # Sinon, IP de la route par défaut
    ip -4 route get 1.1.1.1 2>/dev/null | awk '{
        for (i=1; i<=NF; i++)
            if ($i == "src") {
                print $(i+1)
                exit
            }
    }'
end

# Nom de connexion
function get_connection
    # VPN prioritaire
    if ip link show tun0 2>/dev/null | string match -q '*UP*'
        echo "tun0"
        return
    end

    # Connexion classique
    if command -v nmcli >/dev/null 2>&1
        nmcli -t -f DEVICE connection show --active 2>/dev/null | head -n1
    else
        ip route show default 2>/dev/null | awk '{print $5; exit}'
    end
end

function fish_prompt
    # Début du prompt
    set_color red
    printf '┌─['
    # Connexion, IP et utilisateur en blanc
    set_color white
    printf '%s' (get_connection)
    set_color red
    printf ']─['
    set_color white
    printf '%s' (get_ip)
    set_color red
    printf ']─['
    set_color white
    printf '%s' (whoami)
    # Hostname en cyan
    set_color yellow
    printf '@'
    set_color brcyan
    printf '%s' (hostname -s)
    # Répertoire en vert
    set_color red
    printf ']─['
    set_color green
    printf '%s' (prompt_pwd)
    # Fin du prompt
    set_color red
    printf ']\n└──╼ '
    set_color yellow
    printf '$ '
    set_color normal
end
