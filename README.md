
## Install setup font
mkdir -p ~/.local/share/fonts && cd /tmp
for f in JetBrainsMono NerdFontsSymbolsOnly; do
  wget -q https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$f.zip
  unzip -o -q $f.zip -d ~/.local/share/fonts/$f
  rm $f.zip
done
fc-cache -fv
fc-list | grep -i "nerd"


## Sync config tmux
- ln -sfn ~/Developer/dotfiles/tmux/tmux.conf ~/.tmux.conf

## Sync config emacse
- ln -sfn ~/Developer/dotfiles/emacs ~/.config/emacs

## Sync config doom (config riêng: init.el, config.el, packages.el)
- ln -sfn ~/Developer/dotfiles/doom ~/.config/doom
- ~/.config/emacs/bin/doom sync

## Sync config baserc
- rm -f ~/.bashrc
- ln -sfn ~/Developer/dotfiles/bash/bashrc ~/.bashrc


## Sync config nvim
- ln -sfn ~/Developer/dotfiles/nvim ~/.config/nvim


## Sync config zed
- ln -sfn ~/Developer/dotfiles/zed ~/.config/zed

## Install server lsp coding
bun add -g typescript typescript-language-server pyright  bash-language-server vscode-langservers-extracted yaml-language-server


### Config c++, c#, java
sudo apt install -y clangd openjdk-21-jdk-headless dotnet-sdk-8.0


## Config github
- Generator ssh key: ssh-keygen -t ed25519 -C "email@gmail.com"
- GitHub → Settings → SSH and GPG keys → New SSH key
