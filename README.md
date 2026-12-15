# GitHub setup for Windows and Ubuntu

Set up Git and GitHub CLI on Windows or Ubuntu. Use the same package on each PC. Each person signs in with their own GitHub.com account.

## Ubuntu

1. [Download the ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main) and extract it.
2. Open the extracted folder containing this README. Right-click an empty area and choose **Open in Terminal**.
3. Run the following command as your regular Ubuntu user.

```bash
bash ubuntu/setup.sh
```

4. Enter your GitHub username. If asked for a sudo password, type your Ubuntu password and press Enter. Password characters stay hidden.
5. Follow the browser prompts if needed. Press Enter twice for the default commit details, then enter an old GitHub CLI username to remove or press Enter to skip.
6. Look for **Ready for GitHub HTTPS**. Run `gh api --hostname github.com user --jq .login` to verify your account.

Read the [Ubuntu guide](ubuntu/README.md) for installation details, account security and troubleshooting.

## Windows

1. Sign in to Windows as the person who will use Git. Download [the setup ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main) or choose **Code → Download ZIP**.
2. Right-click the ZIP, select **Extract All**, then open the folder containing `Start-Setup.cmd`.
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

## Start a project

Replace OWNER and REPO with the team and project names. You need repository access.

```powershell
gh repo clone OWNER/REPO
cd REPO
git remote -v
```

See [the walkthrough](READ-ME.txt) for a first push and troubleshooting.

## Windows setup details

- Requires Windows PowerShell 5.1 or later, internet access and WinGet for missing tools. Existing installations are reused.
- Sets global Git author details, the initial branch to `main`, `push.default` to `simple` and `push.autoSetupRemote` to `true` for the current Windows user.
- Uses GitHub CLI for GitHub.com HTTPS authentication. Existing SSH remotes and repository-specific settings remain unchanged.
- The launcher uses a temporary PowerShell execution policy for this run. Review [the script](Setup-GitHub.ps1) before running it and follow your organization's software policy.
- Setup does not clone, create or push any project. Test on one Windows PC before distributing to a larger group.
