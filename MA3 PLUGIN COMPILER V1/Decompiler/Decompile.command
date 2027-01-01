#!/bin/zsh
DECOMPILER_DIR="${0:A:h}"
cd -- "$DECOMPILER_DIR" || exit 1
if command -v python3 >/dev/null 2>&1; then
    python3 "$DECOMPILER_DIR/decompile_folder.py"
elif [[ -x /opt/homebrew/bin/python3 ]]; then
    /opt/homebrew/bin/python3 "$DECOMPILER_DIR/decompile_folder.py"
else
    print 'Python 3 was not found. Please install Python 3.'
fi
print '\nPress Return to close this window.'
read -r DECOMPILER_CLOSE
