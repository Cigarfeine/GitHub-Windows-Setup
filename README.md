# Git & GitHub setup for Windows and Ubuntu

Install Git and GitHub CLI, sign in to GitHub.com, and set up HTTPS pushes. Each person runs setup once under their own computer account.

**[Download the setup ZIP](https://codeload.github.com/Cigarfeine/GitHub-Windows-Setup/zip/refs/heads/main)** · [Windows guide](Windows/README.md) · [Ubuntu guide](Ubuntu/README.md)

## 01 / Choose your system

Extract the ZIP before running anything. Open the folder for your operating system.

| Folder | How to start | What you need |
| --- | --- | --- |
| [Windows](Windows/) | Double-click **Start-Setup.cmd**. Keep both scripts together. | PowerShell 5.1 or later and WinGet for missing tools |
| [Ubuntu](Ubuntu/) | Right-click inside the folder, choose **Open in Terminal**, then run `bash setup.sh`. | APT and sudo access if installation is needed |

Run setup as your regular user. Approve installation prompts only if you’re authorized to install software.

## 02 / Sign in

1. Enter your GitHub username without the `@`. Setup checks for a saved login first.
2. If GitHub shows a device code, confirm the account in your browser before approving. Keep the code private.
3. Press **Enter twice** to use your username and GitHub noreply email for commits. You can also enter your preferred author name and verified email.
4. Press **Enter** to keep other accounts. To sign an old account out of GitHub CLI, enter its username instead. Browser and editor sessions stay signed in.

## 03 / Check your identity

When you see **Ready for GitHub HTTPS**, open a new terminal and run these commands.

```sh
gh api --hostname github.com user --jq .login
git config --global user.name
git config --global user.email
```

The first line shows the GitHub account you signed in with. The next two show the default name and email on your commits. Check all three before your first push.

**Ready to push?** Follow the [Windows example](Windows/README.md#first-push) or [Ubuntu example](Ubuntu/README.md#first-push) in a repository where you have write access.

<details>
<summary>What changes on this computer?</summary>

- Setup installs missing tools and configures GitHub CLI to handle GitHub.com HTTPS authentication. Ubuntu may add the official GitHub CLI APT repository.
- It sets your user-wide Git identity, uses `main` for new repositories and enables automatic upstream tracking on supported Git versions.
- Existing SSH remotes and repository-specific settings stay in place. Setup does not create repositories or push code.

Review the [Windows launcher](Windows/Start-Setup.cmd), [PowerShell script](Windows/Setup-GitHub.ps1) or [Ubuntu script](Ubuntu/setup.sh) before running them.

</details>
