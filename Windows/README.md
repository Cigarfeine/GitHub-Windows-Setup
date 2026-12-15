# Windows setup

Use your own Windows and GitHub accounts. Keep both setup files together in the Windows folder.

## First run

1. Sign in to Windows as the person who will use Git. Download [the setup ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main) or choose **Code → Download ZIP**.
2. Right-click the ZIP, select **Extract All**, then open **Windows** inside the extracted folder.
3. Double-click **Start-Setup.cmd**. Enter your GitHub username without the @ sign. If Git or GitHub CLI is missing, WinGet installs it. Approve expected installation prompts if authorized.
4. If prompted, follow GitHub's browser sign-in instructions. Check the account before approving the device code. Never share the code.
5. Press **Enter** at both commit prompts to use your username and GitHub noreply address, or enter your preferred author name and verified email. These details appear in commits.
6. To remove a previous GitHub CLI login, enter the old username shown in the account list. Otherwise press **Enter**. Browser and editor logins are separate.
7. Wait for **Ready for GitHub HTTPS**. Open a new PowerShell window and check the active account and commit identity.

```powershell
git --version
gh --version
gh api --hostname github.com user --jq .login
git config --global user.name
git config --global user.email
```

## First push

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

## What changes

- Requires Windows PowerShell 5.1 or later, internet access and WinGet for missing tools. Existing installations are reused.
- Sets global Git author details, the initial branch to `main`, `push.default` to `simple` and `push.autoSetupRemote` to `true` for the current Windows user.
- Uses GitHub CLI for GitHub.com HTTPS authentication. Existing SSH remotes and repository-specific settings remain unchanged.
- The launcher uses a temporary PowerShell execution policy for this run. Review [the script](Setup-GitHub.ps1) before running it and follow your organization's software policy.
- Setup does not clone, create or push any project. Test on one Windows PC before distributing to a larger group.

## Troubleshooting

- **Missing WinGet** — Install or update App Installer through Microsoft Store or contact IT.
- **Wrong account** — Switch accounts in your browser and rerun setup. Check saved logins with `gh auth status`.
- **Permission denied on push** — Check `git remote -v`, your repository invitation, organization sign-in and write access.
