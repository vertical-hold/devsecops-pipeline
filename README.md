# Automated DevSecOps Security Pipeline

[![Security Pipeline](https://github.com/vertical-hold/devsecops-pipeline/actions/workflows/security.yml/badge.svg?branch=main)](https://github.com/vertical-hold/devsecops-pipeline/actions/workflows/security.yml)

A GitHub Actions pipeline that scans every Pull Request for leaked secrets, insecure Python code, and Docker and AWS Terraform misconfigurations. If a scanner finds a problem, the merge is blocked.

I built this as a hands-on learning project. I planted security problems on purpose, proved that the pipeline blocked them, then fixed them.

> **Note:** The leaked key in this project is fake, and the `insecure` folder is unsafe on purpose. Do not use it in a real project.

## How it works

1. I open a Pull Request.
2. Three scanners run automatically.
3. If any scanner fails, a branch rule blocks the merge into `main`.

| Scanner | What it checks |
|---|---|
| Gitleaks | Secrets and keys in the branch's commit history |
| Semgrep | Insecure patterns in the Python code |
| Trivy | Misconfigurations in the Dockerfile and Terraform files |

## Part 1: The pipeline blocks vulnerable code

[Pull Request #1](https://github.com/vertical-hold/devsecops-pipeline/pull/1) contained the planted problems. All three scanners failed, and merging was blocked.

![Three failed checks and a disabled merge button](screenshots/02-pull-request-blocked.png)

### What the scanners caught

**Gitleaks** found the hardcoded key. The key is hidden in the log so that it does not leak again.

![Gitleaks report](screenshots/03-gitleaks-finding.png)

**Semgrep** found the command injection.

![Semgrep report](screenshots/04-semgrep-finding.png)

**Trivy** found the container running as root and the AWS misconfigurations.

![Trivy report](screenshots/05-trivy-finding.png)

## Part 2: The fixes

| Problem | Risk | Fix |
|---|---|---|
| Hardcoded API key | Anyone who can see the code can steal it | Read the key from an environment variable |
| Command injection | An attacker can run their own commands | Accept only a valid IPv4 address and do not use a shell |
| Container runs as root | A break-in has more power | Run the app as an ordinary user |
| Public S3 bucket | Strangers can read stored files | Turn on all four public access blocks and remove the public policy |
| SSH open to the internet | Attackers can keep trying to log in | Allow only private network addresses |

I made the fixes on a new branch created from `main`. Deleting a secret in a later commit still leaves it in the Git history, so this kept the fake key out of `main` completely.

All three scanners passed, and the fixes were merged.

![Three passed checks](screenshots/06-pull-request-passed.png)

![Merged Pull Request](screenshots/07-pull-request-merged.png)

## Security decisions

- **Pinned versions:** The scanners and the checkout action are locked to exact versions, so a changed version tag cannot swap in different code.
- **Least privilege:** The pipeline can read the code but cannot change it.
- **Protected main branch:** Changes need a Pull Request and three passing checks.
- **Accepted risk:** Trivy recommends a customer managed encryption key, which costs money. This demo uses free AES256 encryption instead, and the reason is written in the Terraform file.
- **Report-only scan:** Trivy still reports on the `insecure` folder, but that folder does not fail the pipeline because it is a deliberate example.

## Limits

- Passing scans do not prove that code is completely secure. They only show that these tools found none of the problems they are set to block.
- Trivy checks how the Dockerfile is written. It does not scan the packages inside the finished image.

## Project structure

| Path | Purpose |
|---|---|
| `.github/workflows/security.yml` | The security pipeline |
| `app.py` | Small Flask web app |
| `Dockerfile` | Container setup |
| `insecure/main.tf` | Misconfigured AWS example |
| `secure/main.tf` | Hardened AWS version |
| `screenshots/` | Evidence used in this README |

## Next step

Deploy the insecure Terraform to a real AWS account, fix it live, then destroy it.