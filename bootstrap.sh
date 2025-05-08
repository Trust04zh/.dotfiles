#!/bin/bash
set -x

mv ~/.zshrc ~/.zshrc.bak
mv ~/.tmux.conf ~/.tmux.conf.bak
# ln -sf "~/.dotfiles/.zshrc" ~/.zshrc  # not ok, ~ not expands
ln -sf ~/.dotfiles/.zshrc ~/.zshrc  # ok
ln -sf "$HOME/.dotfiles/.zshrc" ~/.zshrc
ln -sf "$HOME/.dotfiles/.tmux.conf" ~/.tmux.conf

sudo apt update
sudo apt install -y git tmux zsh

git clone https://github.com/ajeetdsouza/zoxide.git ~/.zoxide
~/.zoxide/install.sh
# echo 'eval "$(zoxide init zsh --cmd zo)"' >> ~/.zshrc

git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install --all --no-update-rc --no-bash --no-fish  # --all skip interaction
# ~/.fzf/install --key-bindings --completion --no-bash --no-fish
# ~/.fzf/install --update-rc --no-bash --no-fish
pushd ~/.zsh && git clone https://github.com/zsh-users/zsh-autosuggestions.git && popd
pushd ~/.zsh && git clone https://github.com/zsh-users/zsh-syntax-highlighting.git && popd

git clone https://github.com/tmux-plugins/tpm.git ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/scripts/update_plugin.sh

set +x
