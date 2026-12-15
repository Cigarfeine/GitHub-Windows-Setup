# Ubuntu setup

Use your normal Ubuntu account. You need internet access and permission to use sudo if software needs installing. Each user should run setup separately. Try one machine before deploying to a group.

## First run

1. [Download the ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main). In Files, open Downloads, right-click the ZIP and choose **Extract Here**.
2. Open the extracted folder, then open **ubuntu**. Right-click an empty area and choose **Open in Terminal**.
3. Run `bash setup.sh` from this folder. If you opened the parent folder instead, run `bash ubuntu/setup.sh`. Do not prefix either command with sudo.
4. Enter your GitHub.com username without @. If sudo prompts for a password, enter your Ubuntu password. Nothing appears while you type.
5. Setup tries to reuse a saved login. If a device code appears, open the link shown by GitHub CLI, check which account is signed in and enter the code. Never share it. If the wrong account opens, switch accounts in the browser before approving.
6. After verification, press Enter twice to use your username and GitHub noreply address. You can also type your preferred author name and a verified email. Commit details are visible to people who can read the repository.
7. To sign out an older GitHub CLI account, type its username from the displayed list. Press Enter on a new machine. This leaves browser and editor sessions alone.
8. Wait for **Ready for GitHub HTTPS**, then check your configuration.

```bash
git --version
gh --version
gh api --hostname github.com user --jq .login
git config --global user.name
git config --global user.email
```

## First push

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

## What changes

- Missing Git is installed through APT. If GitHub CLI is missing or lacks account switching, setup installs curl and CA certificates as needed and uses the [official GitHub CLI APT repository](https://github.com/cli/cli/blob/trunk/docs/install_linux.md). A new source uses a checksum-verified keyring. The APT source remains available for updates.
- The current user's Git defaults become HTTPS authentication through GitHub CLI for github.com, the selected author identity, main for new repositories, simple pushes and automatic upstream tracking on supported Git versions. Existing SSH remotes stay unchanged.
- GitHub CLI can fall back to storing credentials in a plain text file when no secure credential store is available. Check [GitHub's login guidance](https://cli.github.com/manual/gh_auth_login) before signing in on a shared or headless system. Never share your GitHub CLI configuration directory.

## Troubleshooting

- **Wrong account** — Check the browser login and run setup again. Use `gh auth status` to review saved accounts.
- **Token override** — If appropriate, run `unset GH_TOKEN GITHUB_TOKEN` in this terminal and retry. Do not paste token values into chat or logs.
- **Checksum mismatch** — Stop and check the official installation guide for a key rotation. Keep the verification step enabled.
- **Permission denied on push** — Check `git remote -v`, your repository invitation and write permissions. Signing in does not grant project access.
