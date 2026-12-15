#!/usr/bin/env bash
set -euo pipefail

fail() { printf 'Setup stopped. %s\n' "$*" >&2; exit 1; }
valid_login() { [[ $1 =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]{0,99}$ ]]; }
has_multi_account() { command -v gh >/dev/null && gh auth switch --help >/dev/null 2>&1; }

install_tools() {
    local packages=() keyring source
    command -v git >/dev/null || packages+=(git)
    if ! has_multi_account; then
        packages+=(ca-certificates curl)
    fi
    if (( ${#packages[@]} )); then
        command -v sudo >/dev/null || fail 'Ask your administrator to install Git and GitHub CLI.'
        sudo apt-get update
        sudo apt-get install -y "${packages[@]}"
    fi
    if ! has_multi_account; then
        echo 'Configuring the official GitHub CLI APT repository for account switching.'
        keyring=/etc/apt/keyrings/githubcli-archive-keyring.gpg
        source=/etc/apt/sources.list.d/github-cli.list
        if ! grep -qs 'https://cli.github.com/packages' /etc/apt/sources.list /etc/apt/sources.list.d/*.{list,sources}; then
            [[ ! -e $source ]] || fail "Review the existing $source before continuing."
            tmp=$(mktemp)
            trap 'rm -f -- "$tmp"' EXIT
            curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o "$tmp"
            # SHA256 published in github.com/cli/cli/blob/trunk/docs/install_linux.md
            echo "6084d5d7bd8e288441e0e94fc6275570895da18e6751f70f057485dc2d1a811b  $tmp" |
                sha256sum -c - || fail 'GitHub CLI keyring checksum mismatch. Check the official installation guide.'
            sudo install -d -m 0755 /etc/apt/keyrings
            sudo install -m 0644 "$tmp" "$keyring"
            rm -f -- "$tmp"
            trap - EXIT
            echo "deb [arch=$(dpkg --print-architecture) signed-by=$keyring] https://cli.github.com/packages stable main" |
                sudo tee "$source" >/dev/null
        fi
        sudo apt-get update
        sudo apt-get install -y gh
        hash -r
        has_multi_account || fail 'Check which gh is first on PATH. A version with gh auth switch is required.'
    fi
}

active_login() { gh api --hostname github.com user --jq .login; }
main() {
    local wanted login id name email old help
    local logout_args=()
    (( EUID != 0 )) || fail 'Run as your regular user without sudo. Only installation needs sudo.'
    [[ $(. /etc/os-release && echo "$ID") == ubuntu ]] || fail 'This installer is for Ubuntu.'
    [[ -z ${GH_TOKEN:-} && -z ${GITHUB_TOKEN:-} ]] || fail 'Unset GH_TOKEN and GITHUB_TOKEN for this terminal before signing in.'
    read -rp 'GitHub.com username (without @): ' wanted
    valid_login "$wanted" || fail 'Enter a username without @.'
    install_tools
    git --version
    gh --version
    login=$(active_login 2>/dev/null || true)
    if [[ ${login,,} != ${wanted,,} ]]; then
        if ! gh auth switch --hostname github.com --user "$wanted" 2>/dev/null ||
           [[ $(active_login 2>/dev/null | tr '[:upper:]' '[:lower:]') != "${wanted,,}" ]]; then
            echo "Check that your browser shows $wanted before approving the device code."
            gh auth login --hostname github.com --web --git-protocol https
        fi
    fi
    login=$(active_login)
    [[ ${login,,} == ${wanted,,} ]] || fail "Signed in as $login instead of $wanted. Check your browser account and rerun."
    id=$(gh api --hostname github.com user --jq .id)
    [[ $id =~ ^[0-9]+$ ]] || fail 'Could not verify your GitHub user ID.'
    echo "Verified github.com/$login. Press Enter twice to use the defaults for this Ubuntu user."
    read -rp "Public commit author name [$login]: " name
    read -rp "Public commit email [$id+$login@users.noreply.github.com]: " email
    name=${name:-$login}
    email=${email:-$id+$login@users.noreply.github.com}
    [[ $name =~ [^[:space:]] && $name != *'<'* && $name != *'>'* ]] || fail 'Invalid author name.'
    [[ $email =~ ^[^@[:space:]\<\>]+@[^@[:space:]\<\>]+$ ]] || fail 'Invalid email address.'
    gh config set git_protocol https --host github.com
    gh auth setup-git --hostname github.com
    git config --global user.name "$name"
    git config --global user.email "$email"
    git config --global init.defaultBranch main
    git config --global push.default simple
    git config --global push.autoSetupRemote true
    gh auth status --hostname github.com || true
    read -rp 'Old GitHub CLI username to sign out locally (Enter to skip): ' old
    if [[ -n $old ]]; then
        valid_login "$old" && [[ ${old,,} != ${login,,} ]] || fail 'Invalid or active username. No account was removed.'
        help=$(gh auth logout --help)
        [[ $help != *--no-revoke* ]] || logout_args+=(--no-revoke)
        gh auth logout --hostname github.com --user "$old" "${logout_args[@]}"
    fi
    [[ $(active_login) == "$login" ]] || fail 'Active account changed. Rerun before pushing.'
    echo "Ready for GitHub HTTPS as $login."
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main; fi
