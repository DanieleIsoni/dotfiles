#!/bin/zsh

echo "export DOTFILES_DIR=$(dirname $(realpath "$0"))" > $HOME/.dotfiles-dir
source $HOME/.dotfiles-dir
source $DOTFILES_DIR/utils.sh

export USERNAME=$(whoami)

# oh-my-zsh
if [ ! -d $HOME/.oh-my-zsh ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

OMZ_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
OMZ_CUSTOM_PLUGINS=$OMZ_CUSTOM/plugins
ZEROBREW_PLUGIN=$OMZ_CUSTOM_PLUGINS/zerobrew
if [ ! -d $ZEROBREW_PLUGIN ]; then
    ln -sf $DOTFILES_DIR/oh-my-zsh/custom/plugins/zerobrew $ZEROBREW_PLUGIN
fi
if is_linux; then
    sudo apt update
    sudo apt -y install --no-install-recommends apt-utils dialog 2>&1

    sudo apt install -y \
        zsh \
        gcc pkg-config libxml2-dev libxmlsec1-dev libxmlsec1-openssl \
        libffi-dev build-essential zlib1g-dev libreadline-dev libsqlite3-dev liblzma-dev libbz2-dev
    which brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    which zb >/dev/null || /bin/bash -c "$(curl -sSL https://raw.githubusercontent.com/lucasgelfond/zerobrew/main/install.sh)"
elif is_macos; then
    which brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    which zb >/dev/null || /bin/bash -c "$(curl -sSL https://raw.githubusercontent.com/lucasgelfond/zerobrew/main/install.sh)"
else
    echo "Unsupported OS"
    exit 1
fi

zb completion zsh > $ZEROBREW_PLUGIN/zerobrew-completions.zsh

if [ -f ~/.zshrc ]; then
    mv ~/.zshrc ~/.zshrc.old
fi
ln -sf $DOTFILES_DIR/.zshrc ~/.zshrc
if is_linux; then sudo chsh -s /usr/bin/zsh $USERNAME; fi

source ~/.zshrc

# install fonts
if is_macos; then
    brew install --cask font-jetbrains-mono-nerd-font
fi

# oh-my-zsh plugins
ZSH_AUTOSUGGESTIONS_DIR=$OMZ_CUSTOM_PLUGINS/zsh-autosuggestions
if [ ! -d $ZSH_AUTOSUGGESTIONS_DIR ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_AUTOSUGGESTIONS_DIR
fi
ZSH_SYNTAX_HIGHLIGHTING_DIR=$OMZ_CUSTOM_PLUGINS/zsh-syntax-highlighting
if [ ! -d $ZSH_SYNTAX_HIGHLIGHTING_DIR ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git $ZSH_SYNTAX_HIGHLIGHTING_DIR
fi
ZSH_VI_MODE_DIR=$OMZ_CUSTOM_PLUGINS/zsh-vi-mode
if [ ! -d $ZSH_VI_MODE_DIR ]; then
    git clone https://github.com/jeffreytse/zsh-vi-mode $ZSH_VI_MODE_DIR
fi
FZF_TAB_DIR=$OMZ_CUSTOM_PLUGINS/fzf-tab
if [ ! -d $FZF_TAB_DIR ]; then
    git clone https://github.com/Aloxaf/fzf-tab $FZF_TAB_DIR
fi
GIT_AUTO_STATUS_DIR=$OMZ_CUSTOM_PLUGINS/git-auto-status
if [ ! -d $GIT_AUTO_STATUS_DIR ]; then
    ln -sf $DOTFILES_DIR/oh-my-zsh/custom/plugins/git-auto-status $GIT_AUTO_STATUS_DIR
fi

# install some things
which mise >/dev/null || brew install mise
which atuin >/dev/null || brew install atuin
which bat >/dev/null || brew install bat
which bw >/dev/null || brew install bitwarden-cli
which bpytop >/dev/null || brew install bpytop
which claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash
which codex >/dev/null || brew install codex
which delta >/dev/null || brew install git-delta
which fd >/dev/null || brew install fd
which fzf >/dev/null || (brew install fzf && $(brew --prefix)/opt/fzf/install --key-bindings --completion --update-rc)
which gh >/dev/null || brew install gh
which git >/dev/null || brew install git
which git-flow >/dev/null || brew install git-flow-avh
which gpg >/dev/null || brew install gnupg
which gum >/dev/null || brew install gum # Needed for sesh
which jq >/dev/null || brew install jq
which k9s >/dev/null || brew install k9s
which lazydocker >/dev/null || brew install lazydocker
which lazygit >/dev/null || brew install lazygit
which lazysql >/dev/null || brew install lazysql
which mosh >/dev/null || brew install mosh
# which nu >/dev/null || brew install nushell
which nvim >/dev/null || brew install neovim
which rich >/dev/null || brew install rich-cli
which rg >/dev/null || brew install ripgrep
which visidata >/dev/null || brew install saulpw/vd/visidata
which sesh >/dev/null || brew install joshmedeski/sesh/sesh
which speedtest >/dev/null || brew install speedtest-cli
which starship >/dev/null || brew install starship
which tmux >/dev/null || brew install tmux
which uv >/dev/null || brew install uv
which wget >/dev/null || brew install wget
which yazi >/dev/null || brew install yazi ffmpegthumbnailer ffmpeg sevenzip poppler imagemagick
which zoxide >/dev/null || brew install zoxide

if is_macos; then
    # change spacing in menu bar
    defaults -currentHost write -globalDomain NSStatusItemSpacing -int 8

    which zen >/dev/null || brew install zen
    which orb >/dev/null || brew install orbstack
    which ghostty >/dev/null || brew install --cask ghostty

    brew install bitwarden
    brew install rocket
    brew install shortcat
    brew install --cask TheBoredTeam/boring-notch/boring-notch
    brew install --cask jordanbaird-ice
    brew install --cask karabiner-elements
    brew install --cask logi-options-plus
    brew install --cask raycast
    brew install --cask rectangle
    brew install --cask stats


    command -v mas >/dev/null
    if [ $? -ne 0 ]; then
        if [ $(uname -p) = i386 ]; then
            echo "\033[0;31mInstall mas from https://github.com/mas-cli/mas/releases since you are on an Intel Mac\033[0m";
            exit 1;
        else
            which mas >/dev/null || brew install mas
        fi
    fi
    mas install 1429033973 # RunCat
    mas install 1475387142 # Tailscale
    mas install 747648890  # Telegram
    mas install 1607635845 # Velja
    mas install 310633997 # WhatsApp

    # https://www.superlogical.com/rex/docs/installation
    if [ ! -d /Applications/Rex.app ] && [ ! -d "$HOME/Applications/Rex.app" ]; then
        (
            tmp=$(mktemp -d) || exit 1
            trap 'if [ -d "$tmp/mount" ]; then hdiutil detach "$tmp/mount"; fi
                  rm -f "$tmp/Rex.dmg"; rmdir "$tmp"' EXIT
            curl -fsSL https://blob.superlogical.com/download/rex-app/stable/latest.dmg -o "$tmp/Rex.dmg" || exit 1
            hdiutil attach -readonly -nobrowse -mountpoint "$tmp/mount" "$tmp/Rex.dmg" || exit 1
            codesign --verify --strict -R='anchor apple generic and identifier "com.superlogical.rex" and certificate leaf[subject.OU] = "AG92C3PT77"' "$tmp/mount/Rex.app" || exit 1
            ditto "$tmp/mount/Rex.app" /Applications/Rex.app
        )
    fi
elif is_linux; then
    which tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh

    if ! command -v rex >/dev/null; then
        (set -o pipefail; curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh)
    fi
fi

if [ ! -d "$HOME/.virtualenvs" ]; then
    mkdir ~/.virtualenvs
fi

# Configs

CONFIG_DIR="$HOME/.config"
DOTFILES_CONFIG_DIR="$DOTFILES_DIR/config"

mkdir -p $CONFIG_DIR

## GitHub CLI
GH_CONFIG_DIR="$CONFIG_DIR/gh"
if [ ! -e "$GH_CONFIG_DIR" ] && [ ! -L "$GH_CONFIG_DIR" ]; then
    ln -s "$DOTFILES_CONFIG_DIR/gh" "$GH_CONFIG_DIR"
fi

## Codex writes local project trust and runtime settings into this file.
CODEX_CONFIG="${CODEX_HOME:-$HOME/.codex}/config.toml"
if [ ! -e "$CODEX_CONFIG" ] && [ ! -L "$CODEX_CONFIG" ]; then
    mkdir -p -m 700 "$(dirname "$CODEX_CONFIG")" && install -m 600 "$DOTFILES_CONFIG_DIR/codex/config.toml" "$CODEX_CONFIG"
fi

## Ghostty
GHOSTTY_CONFIG_DIR="$CONFIG_DIR/ghostty"
if [ ! -d $GHOSTTY_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/ghostty $GHOSTTY_CONFIG_DIR
fi

## Rex
REX_CONFIG_DIR="$CONFIG_DIR/rex"
if [ ! -d "$REX_CONFIG_DIR" ]; then
    ln -sf "$DOTFILES_CONFIG_DIR/rex" "$REX_CONFIG_DIR"
fi

## Nushell
# NUSHELL_CONFIG_DIR="$HOME/Library/Application Support/nushell"
# NUSHELL_XDG_CONFIG_DIR="$CONFIG_DIR/nushell"
# if [ ! -d $NUSHELL_XDG_CONFIG_DIR ]; then
#     ln -sf $DOTFILES_CONFIG_DIR/nushell $NUSHELL_XDG_CONFIG_DIR
#     ln -sf $NUSHELL_XDG_CONFIG_DIR $NUSHELL_CONFIG_DIR
# fi

## Starship
STARSHIP_CONFIG="$CONFIG_DIR/starship.toml"
if [ ! -f $STARSHIP_CONFIG ]; then
    ln -sf $DOTFILES_CONFIG_DIR/starship.toml $STARSHIP_CONFIG
fi

## Tmux
TMUX_CONFIG_DIR="$CONFIG_DIR/tmux"
if [ ! -d $TMUX_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/tmux $TMUX_CONFIG_DIR
fi

### TPM
TPM_DIR="$TMUX_CONFIG_DIR/plugins/tpm"
if [ ! -d $TPM_DIR ]; then
    git clone https://github.com/tmux-plugins/tpm $TPM_DIR
fi

### Tmux-Powerline
TMUX_P10K_CONFIG_DIR="$CONFIG_DIR/tmux-powerline"
if [ ! -d $TMUX_P10K_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/tmux-powerline $TMUX_P10K_CONFIG_DIR
fi

### Sesh
SESH_CONFIG_DIR="$CONFIG_DIR/sesh"
if [ ! -d $SESH_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/sesh $SESH_CONFIG_DIR
fi

## Atuin
ATUIN_CONFIG="$CONFIG_DIR/atuin/config.toml"
if [ -f $ATUIN_CONFIG ]; then
    mv $ATUIN_CONFIG "${ATUIN_CONFIG}.old"
fi
ln -sf $DOTFILES_CONFIG_DIR/atuin/config.toml $ATUIN_CONFIG

## Docker
DOCKER_CONFIG_DIR="$CONFIG_DIR/docker"
if [ ! -d $DOCKER_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/docker $DOCKER_CONFIG_DIR
fi

## KarabinerElements
KARABINER_CONFIG_DIR="$CONFIG_DIR/karabiner"
if [ ! -d $KARABINER_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/karabiner $KARABINER_CONFIG_DIR
fi

## LazyGit
LAZYGIT_CONFIG_DIR="$CONFIG_DIR/lazygit"
if [ ! -d $LAZYGIT_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/lazygit $LAZYGIT_CONFIG_DIR
fi

## Mise
MISE_CONFIG_DIR="$CONFIG_DIR/mise"
if [ ! -d $MISE_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/mise $MISE_CONFIG_DIR
fi

## Neovim
NVIM_CONFIG_DIR="$CONFIG_DIR/nvim"
if [ ! -d $NVIM_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/nvim $NVIM_CONFIG_DIR
fi

## YamlFmt
YAMLFMT_CONFIG_DIR="$CONFIG_DIR/yamlfmt"
if [ ! -d $YAMLFMT_CONFIG_DIR ]; then
    ln -sf $DOTFILES_CONFIG_DIR/yamlfmt $YAMLFMT_CONFIG_DIR
fi

source ~/.zshrc

zsh $DOTFILES_DIR/install-mise-plugins.sh
