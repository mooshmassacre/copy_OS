#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 @moosmassacre <mooshmassacre@mail.com>
#
# Opens copy_OS.py. If this Mac does not have the latest Python, installs it
# from python.org first. macOS asks for an administrator password to install.

LATEST_URL='https://www.python.org/downloads/latest/python3/'

pause_on_error() {
    if [ -t 0 ]; then
        printf '\nPress Enter to close...'
        IFS= read -r unused
    fi
}

# Sets LATEST, such as 3.15.3. python.org redirects its "latest" address to a
# page named after the version without dots, such as python-3153.
get_latest() {
    LATEST=''
    local url
    url="$(curl -s -m 10 -o /dev/null -w '%{redirect_url}' "$LATEST_URL")"
    if [[ "$url" =~ /python-(3)([0-9][0-9])([0-9]+)/?$ ]]; then
        LATEST="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.${BASH_REMATCH[3]}"
    fi
}

# Sets COPY_OS_PYTHON to a working Python of at least the given version.
find_python() {
    local wanted="${1//./,}" candidate
    COPY_OS_PYTHON=''
    # Finder may provide a different PATH from an interactive Terminal session.
    for candidate in "$(command -v python3 2>/dev/null)" \
        /Library/Frameworks/Python.framework/Versions/3.*/bin/python3 \
        /opt/homebrew/bin/python3 /usr/local/bin/python3 /usr/bin/python3; do
        [ -n "$candidate" ] && [ -x "$candidate" ] || continue
        # Without Apple's developer tools, this one only opens an install prompt.
        if [ "$candidate" = /usr/bin/python3 ] && ! xcode-select -p >/dev/null 2>&1; then
            continue
        fi
        if "$candidate" -c "import sys; sys.exit(0 if sys.version_info[:3] >= ($wanted) else 1)" >/dev/null 2>&1; then
            COPY_OS_PYTHON="$candidate"
            return 0
        fi
    done
    return 1
}

# Downloads the official installer, checks its signature and runs it.
install_python() {
    local url folder package signature status=1
    url="$(curl -s -L -m 30 "$LATEST_URL" |
        grep -oE 'https://www\.python\.org/ftp/python/[0-9.]+/python-[0-9.]+-macos[0-9]+\.pkg' | head -n 1)"
    [ -n "$url" ] || return 1
    folder="$(mktemp -d)" || return 1
    package="$folder/python.pkg"

    printf '\nDownloading Python %s from python.org, about 80 MB...\n' "$LATEST"
    if curl -f -L --retry 2 --connect-timeout 15 --progress-bar -o "$package" "$url"; then
        if signature="$(pkgutil --check-signature "$package")" &&
            [[ "$signature" == *'Developer ID Installer: Python Software Foundation'* ]]; then
            printf 'Installing Python %s. Enter your Mac password in the window that opens.\n' "$LATEST"
            printf 'This can take a few minutes. Please wait...\n'
            osascript - "$package" >/dev/null <<'APPLESCRIPT' && status=0
on run argv
    do shell script "/usr/sbin/installer -pkg " & quoted form of (item 1 of argv) & " -target /" with prompt "COPY_OS needs to install Python." with administrator privileges
end run
APPLESCRIPT
        else
            printf 'The download is not a valid Python installer and was not opened.\n'
        fi
    fi
    rm -f -- "$package"
    rmdir -- "$folder"
    printf '\n'
    return "$status"
}

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)" || {
    printf 'Could not open the launcher folder.\n'
    pause_on_error
    exit 1
}
cd -- "$SCRIPT_DIR" || exit 1

if [ ! -f "$SCRIPT_DIR/copy_OS.py" ]; then
    printf 'Could not find copy_OS.py in this folder:\n%s\n\n' "$SCRIPT_DIR"
    printf '1. Double-click copy_OS.zip to extract it.\n2. Move start_copy_OS_MAC.command into the extracted folder, next to copy_OS.py.\n3. Double-click start_copy_OS_MAC.command again.\n'
    pause_on_error
    exit 1
fi

printf 'Checking Python...\n'
get_latest
if [ -z "$LATEST" ]; then
    printf 'Could not check for the latest Python. Is this Mac online?\n'
elif ! find_python "$LATEST"; then
    printf 'The latest Python, %s, is not installed on this Mac.\n' "$LATEST"
    install_python
    find_python "$LATEST" || printf 'Python %s could not be installed.\n' "$LATEST"
fi

if [ -z "$COPY_OS_PYTHON" ]; then
    if find_python 3.9.0; then
        printf 'Continuing with the Python already on this Mac.\n'
    else
        printf '\nCOPY_OS needs Python, and it could not be installed automatically.\n'
        printf '1. Check your internet connection and open this launcher again.\n'
        printf '2. If it still fails, install Python yourself from:\n   https://www.python.org/downloads/macos/\n   Then open this launcher again.\n'
        pause_on_error
        exit 1
    fi
fi

export PYTHONUTF8=1
export PYTHONIOENCODING=utf-8
"$COPY_OS_PYTHON" "$SCRIPT_DIR/copy_OS.py"
COPY_OS_EXIT=$?
if [ "$COPY_OS_EXIT" -ne 0 ]; then
    printf '\nCOPY_OS exited with code %s. Review the error above.\n' "$COPY_OS_EXIT"
    pause_on_error
fi
exit "$COPY_OS_EXIT"
