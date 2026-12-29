# Infra-26a | Infrastructure Platform

Terraform infrastructure repository for the Infra-26a platform engineering project.

## Repository layout

- `bootstrap/` — account and Terraform backend bootstrap.
- `modules/` — reusable Terraform modules.
- `resources/` — environment-specific Terraform configurations.
- `.github/workflows/` — Terraform Plan and Apply pipelines.

## Pull request workflow

All changes to `main` must go through a pull request. Never push directly to `main`.

### 1. Start with a Jira ticket

Confirm the task, acceptance criteria, and dependencies. Move it to In Progress when starting work.

### 2. Create a feature branch

```bash
git switch main
git pull origin main
git switch -c feature/KAN-123-short-description
```

Replace the example ticket ID and description with your own. Keep each branch focused on one task.

### 3. Make and commit changes

Review your diff. For Terraform changes, format and validate the affected configuration before pushing. Never commit credentials, secrets, or Terraform state files.

```bash
git status
git add <changed-files>
git commit -m "KAN-123: describe the change"
git push -u origin feature/KAN-123-short-description
```

### 4. Open a pull request

Target `main`. Include the Jira ticket ID in the title, explain what changed and why, and request peer review.

### 5. Review and verify

- Obtain two peer approvals.
- Check that required GitHub Actions checks and all applicable Terraform Plan jobs pass. Review the proposed infrastructure changes before approving.
- Resolve review conversations and keep the branch up to date with `main`.
- New reviewable commits invalidate previous approvals; request review again.

For documentation-only changes, no Terraform directories should be selected for planning.

### 6. Merge and close

Merge only after GitHub allows it and the change has been reviewed. Delete the feature branch, verify the result, and move the Jira ticket to Done once its acceptance criteria are met.

## CI/CD behavior

| Event | Workflow | Purpose |
| --- | --- | --- |
| Pull request to `main` | Terraform Plan | Detect affected Terraform directories and preview changes. |
| Push to `main` after merge | Terraform Apply | Apply the affected Terraform configurations. |

Changes to shared modules can trigger plans or applies for dependent Terraform configurations. Documentation-only changes should not apply AWS resources.

Do not bypass required checks or approvals. If a check is missing or stays pending, investigate the workflow before merging.
