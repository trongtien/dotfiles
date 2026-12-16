# dotfiles
Install config ubuntu: Bash, Git, Tmux, Neovim, Zed.

## Cấu trúc

| Thư mục / file            | Nội dung                                                      | Link tới            |
|---------------------------|---------------------------------------------------------------|---------------------|
| `bash/bashrc`             | Alias, PATH (bun, go, dotnet, cargo, uv)                      | `~/.bashrc`         |
| `gitconfig`               | Cấu hình git (pull rebase, delta, gpg sign, alias)            | `~/.gitconfig`      |
| `gitignore_global`        | Gitignore toàn máy (`target/`, file Eclipse/jdtls tự sinh)    | `~/.config/git/ignore` |
| `tmux/tmux.conf`          | Prefix `C-a`, di chuyển pane kiểu vim                         | `~/.tmux.conf`      |
| `scripts/tmux-sessionizer`| Chọn project trong `~/Developer` bằng fzf rồi mở session tmux | (thêm vào PATH)     |
| `nvim/`                   | Neovim (vim.pack, LSP, treesitter, oil, snacks), UI kiểu ThePrimeagen (rose-pine-moon) | `~/.config/nvim`    |
| `zed/settings.json`       | Cấu hình Zed (TS, Angular, Java/jdtls)                        | `~/.config/zed/settings.json` |
| `zed/tasks.json`          | Task Zed: tạo khung Java, chạy file Java, Maven, Gradle       | `~/.config/zed/tasks.json` |
| `zed/keymap.json`         | Phím tắt Zed (`ctrl-alt-n …` tạo khung file Java)             | `~/.config/zed/keymap.json` |
| `scripts/java-run`        | Chạy test method/class/all hoặc main, tìm `pom.xml`/`build.gradle` gần file nhất | Zed task (nút ▶) |
| `scripts/java-test-report`| In kết quả từng test case (PASS/FAIL/ERROR/SKIP, `file:dòng`, exception) sau khi chạy test | gọi từ `java-run` |
| `scripts/java-new`        | Điền `package` + class/interface/enum/record cho file `.java` | (Zed task, hoặc thêm vào PATH) |
| `eclipse/plugin_customization.ini` | Preference mặc định Eclipse (Java 21, format, save actions) | `-pluginCustomization` trong `eclipse.ini` |
| `pgadmin/compose.yaml`    | pgAdmin 4 chạy bằng Docker ở cổng 5050                        | —                   |
| `redisinsight/compose.yaml` | Redis Insight chạy bằng Docker ở cổng 5540                  | —                   |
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
| lazydocker  | 0.25.2           | `~/go/bin/lazydocker`    | `go install github.com/jesseduffield/lazydocker@latest` (cần Go), mở trong Neovim bằng `<leader>d` |
| jdtls       | 1.65             | `~/.local/bin/jdtls`     | LSP Java (bản này cần Java 25 để chạy) |
| jdtls (Zed, Neovim) | 1.61.0           | `~/.local/share/jdtls-1.61.0` | Bản mới nhất chạy được trên JDK 21, Zed và Neovim dùng bản này. Tải `https://download.eclipse.org/jdtls/milestones/1.61.0/` |
| Eclipse     | 2026-12 (Java)   | `~/.local/opt/eclipse`   | Xem mục Eclipse bên dưới |

Phiên bản đi kèm từ apt: tmux 3.4, Node 18, Python 3.12, OpenJDK 21, .NET 8, clangd 18.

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

### Eclipse (Java)

```bash
mkdir -p ~/.local/opt && cd /tmp
REL=2026-12
wget https://download.eclipse.org/technology/epp/downloads/release/$REL/R/eclipse-java-$REL-R-linux-gtk-x86_64.tar.gz
tar -xzf eclipse-java-$REL-R-linux-gtk-x86_64.tar.gz -C ~/.local/opt
ln -sfn ~/.local/opt/eclipse/eclipse ~/.local/bin/eclipse
```

Sửa `~/.local/opt/eclipse/eclipse.ini`, ngay trước dòng `-vmargs`:

```
-vm
/usr/lib/jvm/java-21-openjdk-amd64/bin
-pluginCustomization
/home/kelvin/Developer/dotfiles/eclipse/plugin_customization.ini
```

`-vm` cho Eclipse chạy bằng OpenJDK 21 của máy (thay JRE đi kèm) nên JDK 21 thành Installed JRE mặc định. Shortcut menu: `~/.local/share/applications/eclipse.desktop`.

Zed dùng extension `java` (tự cài qua `auto_install_extensions`), chạy jdtls 1.61.0 ở `~/.local/share/jdtls-1.61.0` bằng JDK 21, không tự tải JDK. Từ jdtls 1.62 trở đi cần Java 25 nên không dùng được với JDK 21.

Autocomplete trong Zed: gợi ý hiện ngay khi gõ; `ctrl-space` hoặc `ctrl-n` để mở thủ công, `ctrl-n`/`ctrl-p` để đi xuống/lên trong menu (vì vậy `ctrl-n` trong editor không còn là New File). Lỗi/cảnh báo hiện ngay cuối dòng (`diagnostics.inline`).

Chạy test trong Zed: bấm nút ▶ ở lề trái cạnh `@Test` method / test class / `main` rồi chọn task `java-run: …` (hoặc `ctrl-shift-p` → `task: spawn`). `scripts/java-run` tìm `pom.xml`/`build.gradle` gần file đang mở, dùng `./mvnw`/`./gradlew` nếu có (`mvnw` thiếu `.mvn/` thì dùng `mvn` của máy), nên chạy được cả khi project Maven nằm trong thư mục con của thư mục đang mở. Task mặc định của extension java chỉ tìm build file ở gốc worktree. Chạy xong, `java-test-report` in bảng kết quả từng test case (tên, PASS/FAIL/ERROR/SKIP, thời gian, `file:dòng` Ctrl+click được; test lỗi in exception + message + dòng gây lỗi trong code), đọc từ `target/surefire-reports` / `build/test-results`, không cần sửa `pom.xml`.

Tạo file Java mới trong Zed (giống IDE): tạo file rỗng `Name.java` trong project panel, mở nó rồi bấm `ctrl-alt-n` + `c` class, `i` interface, `e` enum, `r` record, `a` abstract class, `m` class có `main`, `t` JUnit test. `package` lấy theo đường dẫn (sau `src/main/java`, `src/test/java` hoặc `src/`). Script không ghi đè file đã có code.

### pgAdmin 4 (Docker)

```bash
cd ~/Developer/dotfiles/pgadmin && docker compose up -d
```

Mở http://localhost:5050 (desktop mode, không cần đăng nhập, chỉ nghe trên 127.0.0.1). Container tự chạy lại khi bật máy (`restart: unless-stopped`), dữ liệu (server đã lưu) nằm trong volume `pgadmin-data`. pgAdmin dùng network của host (`network_mode: host`), nên kết nối Postgres trên máy (cài trực tiếp hoặc container publish cổng ra 127.0.0.1): Host `127.0.0.1`, port `5432`.

### Redis Insight (Docker)

```bash
cd ~/Developer/dotfiles/redisinsight && docker compose up -d
```

Mở http://localhost:5540 (chỉ nghe trên 127.0.0.1, không cần đăng nhập). Lần đầu chấp nhận điều khoản rồi thêm kết nối: Host `127.0.0.1`, port `6379`, password của Redis nếu có. Container tự chạy lại khi bật máy, kết nối đã lưu nằm trong volume `redisinsight-data`.

## Link config

```bash
DOT=~/Developer/dotfiles

# Bash
rm -f ~/.bashrc
ln -sfn $DOT/bash/bashrc ~/.bashrc

# Git
ln -sfn $DOT/gitconfig ~/.gitconfig
mkdir -p ~/.config/git
ln -sfn $DOT/gitignore_global ~/.config/git/ignore

# Tmux
ln -sfn $DOT/tmux/tmux.conf ~/.tmux.conf
chmod +x $DOT/scripts/tmux-sessionizer

# Neovim
ln -sfn $DOT/nvim ~/.config/nvim

# Zed (link từng file, để themes/ và state của Zed nằm ngoài repo)
mkdir -p ~/.config/zed
ln -sfn $DOT/zed/settings.json ~/.config/zed/settings.json
ln -sfn $DOT/zed/tasks.json    ~/.config/zed/tasks.json
ln -sfn $DOT/zed/keymap.json   ~/.config/zed/keymap.json
chmod +x $DOT/scripts/java-new

source ~/.bashrc
```

## Alias hay dùng (bashrc)

| Alias          | Lệnh |
|----------------|------|
| `ts`           | `tmux-sessionizer`: chọn project rồi mở tmux session |
| `vim`, `vi`    | `nvim` |
| `gs`, `gl`, `gc`, `gp` | `git status`, `git log --graph`, `git commit`, `git push` |
| `reload`       | `source ~/.bashrc` |

## GitHub

```bash
ssh-keygen -t ed25519 -C "email@gmail.com"
cat ~/.ssh/id_ed25519.pub
```

Sau đó vào GitHub → Settings → SSH and GPG keys → New SSH key và dán key vào.

`gitconfig` đang bật `commit.gpgsign = true`, nên cần có GPG key (hoặc chuyển sang ký bằng SSH key theo phần comment trong file).
