bash
#!/usr/bin/env bash

set -e

BIN_DIR="$HOME/.local/bin"
SHELL_NAME=$(basename "${SHELL:-bash}")

case "$SHELL_NAME" in
    zsh)
        SHELL_CONFIG="$HOME/.zshrc"
        ;;
    bash)
        SHELL_CONFIG="$HOME/.bashrc"
        ;;
    *)
        echo "Unsupported shell: $SHELL_NAME"
        exit 1
        ;;
esac

echo "Installing custom commands..."

# Create bin directory
mkdir -p "$BIN_DIR"

# Install search command
cat > "$BIN_DIR/search" <<'SCRIPT'
#!/usr/bin/env bash

if (($# == 0)); then
    echo 'Usage: search phrase' >&2
    exit 2
fi

phrase="$*"

find / -type f -print0 2>/dev/null |
    grep -z -i -F -- "$phrase" |
    tr '\0' '\n'
SCRIPT

# Install purge command
cat > "$BIN_DIR/purge" <<'SCRIPT'
#!/usr/bin/env bash

if (($# == 0)); then
    echo 'Usage: purge phrase' >&2
    exit 2
fi

find / -type f -print0 2>/dev/null |
    grep -z -i -F -- "$*" |
    grep -z -v -x '/' |
    xargs -0 -r -o sudo rm -i -rf --
SCRIPT

# Make commands executable
chmod +x "$BIN_DIR/search" "$BIN_DIR/purge"

# Configure PATH
if ! grep -Fq '.local/bin' "$SHELL_CONFIG" 2>/dev/null; then
    echo '' >> "$SHELL_CONFIG"
    echo '# Custom commands PATH' >> "$SHELL_CONFIG"
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_CONFIG"
fi

# Add PATH to current installer process
export PATH="$BIN_DIR:$PATH"

echo ""
echo "Installation complete!"
echo "Installed commands: search, purge"
echo "Location: $BIN_DIR"
echo "Shell: $SHELL_NAME"
echo ""
echo "Restart your terminal or run:"
echo "source $SHELL_CONFIG"
echo ""
echo "Usage:"
echo "  search firefox"
echo "  purge old-file"