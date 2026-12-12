# dotfiles
Install config ubuntu: Bash, Git, Tmux, Neovim, Doom Emacs, Zed.

## Cấu trúc

| Thư mục / file            | Nội dung                                                      | Link tới            |
|---------------------------|---------------------------------------------------------------|---------------------|
| `bash/bashrc`             | Alias, PATH (bun, go, dotnet, cargo, uv)                      | `~/.bashrc`         |
| `gitconfig`               | Cấu hình git (pull rebase, delta, gpg sign, alias)            | `~/.gitconfig`      |
| `tmux/tmux.conf`          | Prefix `C-a`, di chuyển pane kiểu vim                         | `~/.tmux.conf`      |
| `scripts/tmux-sessionizer`| Chọn project trong `~/Developer` bằng fzf rồi mở session tmux | (thêm vào PATH)     |
| `nvim/`                   | Neovim (lazy.nvim, LSP, treesitter, oil, snacks)              | `~/.config/nvim`    |
| `emacs/`                  | Doom Emacs core                                               | `~/.config/emacs`   |
| `doom/`                   | Config riêng Doom: `init.el`, `config.el`, `packages.el`      | `~/.config/doom`    |
| `zed/`                    | Cấu hình Zed                                                  | `~/.config/zed`     |
| `package.json`            | Dev deps cho LSP: `typescript`, `@angular/language-server`    | —                   |

## Package đã cài trên máy

### Apt

```bash
sudo apt update
sudo apt install -y \
  build-essential cmake pkg-config gettext \
  git curl wget unzip tree jq htop btop \
  tmux fzf ripgrep fd-find bat \
  xclip wl-clipboard fontconfig rofi \
  emacs \
  python3 python3-pip python3-venv \
  nodejs npm \
  clangd openjdk-21-jdk-headless dotnet-sdk-8.0 \
  shellcheck shfmt \
  ibus-unikey
```

Docker (repo riêng của Docker, xem https://docs.docker.com/engine/install/ubuntu/):

```bash
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Trên Ubuntu `fd` là `fdfind` và `bat` là `batcat`; bashrc đã có alias `fd` và `bat`.

### Cài riêng (không qua apt)

| Tool        | Version trên máy | Vị trí                   | Cách cài |
|-------------|------------------|--------------------------|----------|
| Neovim      | 0.13             | `~/.local/bin/nvim`      | Tải release từ https://github.com/neovim/neovim/releases |
| Zed         | 1.32             | `~/.local/bin/zed`       | `curl -f https://zed.dev/install.sh \| sh` |
| Bun         | 1.4              | `~/.bun/bin`             | `curl -fsSL https://bun.sh/install \| bash` |
| Go          | 1.24.1           | `/usr/local/go`          | Xem mục Go bên dưới |
| Rust        | 1.100            | `~/.cargo/bin`           | `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \| sh` |
| uv (Python) | 0.13             | `~/.local/bin/uv`        | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| lazygit     | —                | `/usr/local/bin/lazygit` | Tải release từ https://github.com/jesseduffield/lazygit/releases |
| jdtls       | —                | `~/.local/bin/jdtls`     | LSP Java, dùng trong `nvim/lua/ftplugin/java.lua` |

Phiên bản đi kèm từ apt: Emacs 29.3, tmux 3.4, Node 18, Python 3.12, OpenJDK 21, .NET 8, clangd 18.

> `bash/bashrc` source `~/.local/bin/env` (uv) và `~/.cargo/env` (rustup). Cần cài uv và Rust trước khi link bashrc, nếu không mỗi lần mở shell sẽ báo lỗi.

### Go

```bash
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf go1.24.1.linux-amd64.tar.gz
go install golang.org/x/tools/gopls@latest
go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
go install github.com/sqls-server/sqls@latest
```

### Language server

Cài global bằng bun (đang có: `typescript`, `typescript-language-server`, `pyright`, `bash-language-server`):

```bash
bun add -g typescript typescript-language-server pyright bash-language-server
```

Cài qua Mason trong Neovim (`:Mason`): `vtsls`, `lua-language-server`, `eslint-lsp`, `tailwindcss-language-server`, `rust-analyzer`, `copilot-language-server`, `oxlint`, `oxfmt`, `prettier`, `prettierd`, `stylua`, `selene`, `shellcheck`, `shfmt`, `tree-sitter-cli`.

Dev deps cho LSP trong repo này:

```bash
cd ~/Developer/dotfiles && bun install
```

### Font

```bash
mkdir -p ~/.local/share/fonts && cd /tmp
for f in JetBrainsMono NerdFontsSymbolsOnly; do
  wget -q https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$f.zip
  unzip -o -q $f.zip -d ~/.local/share/fonts/$f
  rm $f.zip
done
fc-cache -fv
fc-list | grep -i "nerd"
```

## Link config

```bash
DOT=~/Developer/dotfiles

# Bash
rm -f ~/.bashrc
ln -sfn $DOT/bash/bashrc ~/.bashrc

# Git
ln -sfn $DOT/gitconfig ~/.gitconfig

# Tmux
ln -sfn $DOT/tmux/tmux.conf ~/.tmux.conf
chmod +x $DOT/scripts/tmux-sessionizer

# Neovim
ln -sfn $DOT/nvim ~/.config/nvim

# Doom Emacs
ln -sfn $DOT/emacs ~/.config/emacs
ln -sfn $DOT/doom  ~/.config/doom
~/.config/emacs/bin/doom sync

# Zed
ln -sfn $DOT/zed ~/.config/zed

source ~/.bashrc
```

## Alias hay dùng (bashrc)

| Alias          | Lệnh |
|----------------|------|
| `ts`           | `tmux-sessionizer`: chọn project rồi mở tmux session |
| `vim`, `vi`    | `nvim` |
| `emacs`        | `emacsclient -c -n -a ""` (tự bật daemon nếu chưa chạy) |
| `emacs-sync`   | `doom sync` |
| `emacs-reset`  | Tắt rồi bật lại Emacs daemon |
| `gs`, `gl`, `gc`, `gp` | `git status`, `git log --graph`, `git commit`, `git push` |
| `reload`       | `source ~/.bashrc` |

## GitHub

```bash
ssh-keygen -t ed25519 -C "email@gmail.com"
cat ~/.ssh/id_ed25519.pub
```

Sau đó vào GitHub → Settings → SSH and GPG keys → New SSH key và dán key vào.

`gitconfig` đang bật `commit.gpgsign = true`, nên cần có GPG key (hoặc chuyển sang ký bằng SSH key theo phần comment trong file).
