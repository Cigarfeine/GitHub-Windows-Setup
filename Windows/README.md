![Git and GitHub CLI setup for Windows](terminal.svg)

[Download ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main) · [Switch to Ubuntu](../Ubuntu/README.md) · [Troubleshooting](#troubleshooting)

## Run setup

Extract the ZIP. Open **Windows** and double-click [`Start-Setup.cmd`](Start-Setup.cmd). Keep [`Setup-GitHub.ps1`](Setup-GitHub.ps1) beside it. Run as the Windows user who will make commits.

If Windows asks for permission, check that the installer is Git or GitHub CLI before approving.

## Sign in

1. Enter your GitHub username without `@`. Setup tries your saved accounts first.
2. If you see a device code, check the username in the browser before approving. Keep the code private.
3. Press **Enter twice** to use your username and GitHub noreply address, or enter the name and email you want people to see on your commits.
4. Press **Enter** to keep other accounts. To sign one out of GitHub CLI, type its old username instead. Browser and editor sessions stay signed in.

## Check your account

When you see **Ready for GitHub HTTPS**, open a new PowerShell window and run these commands. The first prints the account used for GitHub. The next two show the author details for new commits.

```powershell
gh api --hostname github.com user --jq .login
git config --global user.name
git config --global user.email
```

<details>
<summary><strong>Make your first push</strong></summary>

Replace OWNER and REPO with a project you can write to. Choose your own branch name and replace README.md with the file you edited.

```powershell
gh repo clone OWNER/REPO
cd REPO
git remote -v
git switch -c myname/first-change
```

Edit and save your file. Review the staged changes for unintended files or secrets before committing.

```powershell
git status
git add -- README.md
git diff --cached
git commit -m "Update setup instructions"
git push -u origin HEAD
gh pr create --web
```

</details>

<details>
<summary><strong>What changes on this computer</strong></summary>

- Requires Windows PowerShell 5.1 or later, internet access and WinGet for missing tools. Existing installations are reused.
- Sets global Git author details, the initial branch to `main`, `push.default` to `simple` and `push.autoSetupRemote` to `true` for the current Windows user.
- Uses GitHub CLI for GitHub.com HTTPS authentication. Existing SSH remotes and repository-specific settings remain unchanged.
- The launcher uses a temporary PowerShell execution policy for this run. Review [the script](Setup-GitHub.ps1) before running it and follow your organization's software policy.
- Setup does not clone, create or push any project. Test on one Windows PC before distributing to a larger group.

</details>

## Troubleshooting

- **Missing WinGet** — Install or update App Installer through Microsoft Store or contact IT.
- **Wrong account** — Switch accounts in your browser and rerun setup. Check saved logins with `gh auth status`.
- **Permission denied on push** — Check `git remote -v`, your repository invitation, organization sign-in and write access.
