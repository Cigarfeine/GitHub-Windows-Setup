![Git and GitHub CLI setup for Ubuntu](terminal.svg)

[Download ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main) · [Switch to Windows](../Windows/README.md) · [Troubleshooting](#troubleshooting)

## Run setup

Extract the ZIP. Open **Ubuntu**, right-click an empty area and choose **Open in Terminal**. Run [the script](setup.sh) as your regular user.

```bash
bash setup.sh
```

If prompted by `sudo`, enter your Ubuntu password. The terminal hides what you type. Only the installation steps need administrator access.

## Sign in

1. Enter your GitHub username without `@`. Setup tries your saved accounts first.
2. If you see a device code, check the username in the browser before approving. Keep the code private.
3. Press **Enter twice** to use your username and GitHub noreply address, or enter the name and email you want people to see on your commits.
4. Press **Enter** to keep other accounts. To sign one out of GitHub CLI, type its old username instead. Browser and editor sessions stay signed in.

## Check your account

When you see **Ready for GitHub HTTPS**, run these commands. The first prints the account used for GitHub. The next two show the author details for new commits.

```bash
gh api --hostname github.com user --jq .login
git config --global user.name
git config --global user.email
```

<details>
<summary><strong>Make your first push</strong></summary>

Replace OWNER and REPO with a project you can write to. Choose your own branch name and replace README.md with the file you edited.

```bash
gh repo clone OWNER/REPO
cd REPO
git switch -c myname/first-change
```

Edit and save your file. Review the staged changes for unintended files or secrets before committing.

```bash
git add -- README.md
git diff --cached
git commit -m "Update setup instructions"
git push -u origin HEAD
```

</details>

<details>
<summary><strong>What changes on this computer</strong></summary>

- Missing Git is installed through APT. If GitHub CLI is missing or lacks account switching, setup installs curl and CA certificates as needed and uses the [official GitHub CLI APT repository](https://github.com/cli/cli/blob/trunk/docs/install_linux.md). A new source uses a checksum-verified keyring. The APT source remains available for updates.
- The current user's Git defaults become HTTPS authentication through GitHub CLI for github.com, the selected author identity, main for new repositories, simple pushes and automatic upstream tracking on supported Git versions. Existing SSH remotes stay unchanged.
- GitHub CLI can fall back to storing credentials in a plain text file when no secure credential store is available. Check [GitHub's login guidance](https://cli.github.com/manual/gh_auth_login) before signing in on a shared or headless system. Never share your GitHub CLI configuration directory.

</details>

## Troubleshooting

- **Wrong account** — Check the browser login and run setup again. Use `gh auth status` to review saved accounts.
- **Token override** — If appropriate, run `unset GH_TOKEN GITHUB_TOKEN` in this terminal and retry. Do not paste token values into chat or logs.
- **Checksum mismatch** — Stop and check the official installation guide for a key rotation. Keep the verification step enabled.
- **Permission denied on push** — Check `git remote -v`, your repository invitation and write permissions. Signing in does not grant project access.
