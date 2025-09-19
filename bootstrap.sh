#!/bin/bash
set -x

mv $HOME/.zshrc $HOME/.zshrc.bak
mv $HOME/.tmux.conf $HOME/.tmux.conf.bak
ln -sf "$HOME/.dotfiles/.zshrc" $HOME/.zshrc
ln -sf "$HOME/.dotfiles/.tmux.conf" $HOME/.tmux.conf

sudo apt update
sudo apt install -y git tmux zsh

git clone https://github.com/ajeetdsouza/zoxide.git $HOME/.zoxide
$HOME/.zoxide/install.sh
# echo 'eval "$(zoxide init zsh --cmd zo)"' >> $HOME/.zshrc

git clone --depth 1 https://github.com/junegunn/fzf.git $HOME/.fzf
$HOME/.fzf/install --all --no-update-rc --no-bash --no-fish  # --all skip interaction
# $HOME/.fzf/install --key-bindings --completion --no-bash --no-fish
# $HOME/.fzf/install --update-rc --no-bash --no-fish
mkdir -p $HOME/.zsh
pushd $HOME/.zsh && git clone https://github.com/zsh-users/zsh-autosuggestions.git && popd
pushd $HOME/.zsh && git clone https://github.com/zsh-users/zsh-syntax-highlighting.git && popd

git clone https://github.com/tmux-plugins/tpm.git $HOME/.tmux/plugins/tpm
$HOME/.tmux/plugins/tpm/scripts/update_plugin.sh

set +x
