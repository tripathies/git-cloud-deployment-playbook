# Developer workflow: VS Code to GitHub

This is the workstation-side connection. It is separate from the Azure identity used by GitHub Actions.

## 1. Install the workstation tools

Install Visual Studio Code, Git, Azure CLI and Terraform CLI for the infrastructure examples. Install the GitHub Pull Requests extension if you want to create and review PRs in VS Code. Docker Desktop or an approved Docker-compatible engine is useful for local container tests, but it is not required when CI builds images on GitHub-hosted runners.

Verify from the VS Code integrated terminal:

    git --version
    code --version
    az version
    terraform version
    docker version

## 2. Sign in to GitHub from VS Code

1. Open VS Code.
2. Open the Accounts menu.
3. Select Sign in with GitHub and complete browser authorization.
4. Install the GitHub Pull Requests extension by GitHub if required.
5. For authentication failures, open View → Output and select Git.

VS Code's built-in Git integration supports clone, fetch, pull, commit and push after Git is installed. Browser sign-in authorizes the GitHub integration; it does not replace Git itself.

## 3. Clone the playbook

Use Ctrl+Shift+P (Windows/Linux) or Cmd+Shift+P (macOS), run Git: Clone, and paste:

    https://github.com/tripathies/git-cloud-deployment-playbook.git

Choose a local folder and open the cloned repository.

Equivalent terminal commands:

    git clone https://github.com/tripathies/git-cloud-deployment-playbook.git
    cd git-cloud-deployment-playbook
    code .

Verify the remote:

    git remote -v
    git status
    git branch --show-current

Expected remote: origin points to the repository above. Do not clone a ZIP if you intend to push changes; a ZIP has no Git remote or history.

## 4. Work on a branch

Never develop directly on main for governed work.

    git switch main
    git pull --ff-only origin main
    git switch -c feature/add-aks-deployment

Make changes, inspect the diff and run applicable checks:

    git status
    git diff --check
    git diff

For Terraform:

    terraform fmt -check -recursive infra/
    terraform -chdir=infra/environments/dev init -backend=false
    terraform -chdir=infra/environments/dev validate

The backend-disabled initialization is for syntax/provider validation only. It does not test access to the real remote state backend.

For an application, run its own test/build commands from its application directory. Do not run deployment commands against production from a workstation.

## 5. Commit and push

Configure a commit identity once if Git asks:

    git config --global user.name "Your Name"
    git config --global user.email "your-verified-github-email@example.com"

Use a verified email address; do not copy the example address literally.

Then:

    git add .
    git diff --cached
    git commit -m "feat: add AKS deployment workflow"
    git push -u origin feature/add-aks-deployment

In VS Code, the same operations are available in Source Control: review changed files, stage selected changes, enter a message, commit, then Publish Branch / Push.

## 6. Open a Pull Request

1. Open the repository on GitHub or use the GitHub Pull Requests extension.
2. Create a PR from the feature branch into main.
3. Complete the PR template: problem, design, risk, cost, tests, evidence and rollback.
4. Wait for required checks and Code Owner reviews.
5. Merge only after required checks pass.
6. Update the workstation:

       git switch main
       git pull --ff-only origin main
       git branch -d feature/add-aks-deployment

## 7. Understand the different connections

| Connection | What it authenticates | What it does not do |
|---|---|---|
| VS Code GitHub sign-in | VS Code's access to GitHub | Does not sign the workstation into Azure |
| Git Credential Manager / SSH | Git push, pull and fetch | Does not grant Azure resource permissions |
| az login | Your interactive Azure CLI session | Does not authorize GitHub Actions |
| GitHub Actions OIDC | A workflow run exchanging a GitHub-issued token with Microsoft Entra | Does not automatically grant Azure RBAC or Kubernetes permissions |

Do not paste a personal access token into source code, a terminal transcript, a README or a workflow. Prefer VS Code browser sign-in / Git Credential Manager or an organisation-approved SSH key.

## 8. Daily operating sequence

pull main → create branch → edit → local checks → commit → push → PR → review → merge → pull main

The Azure deployment is a later pipeline stage, normally triggered by a protected branch, release tag or approved manual workflow. A successful Git push is not proof that an Azure deployment succeeded.
