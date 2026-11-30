#!/usr/bin/env bash

set -e

function addline() {
    if [ -f "$2" ] && grep -qxF "$1" "$2"; then
        return
    else
        echo appending to "$2"
        echo "$1" >> "$2"
    fi
}

function link() {
    local src=$1
    local tgt=$2
    local tgtfile
    tgtfile=$tgt/$(basename "$src")
    if [ -e "$tgtfile" ]; then
        if [ "$(readlink "$tgtfile")" == "$src" ]; then
            return 0
        fi
    fi
    echo linking "$src"
    ln -s "$src" "$tgt"
}

function gitclone() {
    local url=$1
    local last=${url##*/}
    local name=${last%%.git}
    if [ -d "$name" ]; then
        echo pulling "$name"
        cd "$name" && git pull && cd - > /dev/null
    else
        echo cloning "$name"
        git clone "$url"
    fi
}

addline "source $PWD/.bashrc" ~/.bashrc
addline "source $PWD/.zshrc" ~/.zshrc
addline "source $PWD/.vimrc" ~/.vimrc
mkdir -p ~/.ssh/sockets && chmod 700 ~/.ssh/sockets
addline "Include $PWD/.ssh/config" ~/.ssh/config

# link .config subfolders
mkdir -p ~/.config
for dir in "$PWD"/.config/*; do
    link "$dir" ~/.config
done

if [ ! -f "$PWD"/.config/git/user.config ]; then
    read -rep "git user.name: " name
    read -rep "git user.email: " email
    if [ -n "$name" ] && [ -n "$email" ]; then
        cat << EOF > "$PWD"/.config/git/user.config
[user]
    name = $name
    email = $email
EOF
    fi
fi

# install zsh plugins
mkdir -p ~/.local/share/zsh/completions
cd ~/.local/share/zsh
gitclone https://github.com/zdharma-continuum/fast-syntax-highlighting.git
gitclone https://github.com/zsh-users/zsh-autosuggestions.git
gitclone https://github.com/zsh-users/zsh-history-substring-search.git
gitclone https://github.com/Aloxaf/fzf-tab.git

if command -v kubectl >/dev/null 2>&1; then
    kubectl completion zsh > ~/.local/share/zsh/completions/_kubectl
fi
if command -v docker >/dev/null 2>&1; then
    docker completion zsh > ~/.local/share/zsh/completions/_docker
fi

cd - > /dev/null

