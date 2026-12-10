# portfolio-s3-cloudfront

[![Deploy portfolio](https://github.com/ber0ng/portfolio-s3-cloudfront/actions/workflows/deploy.yml/badge.svg)](https://github.com/ber0ng/portfolio-s3-cloudfront/actions/workflows/deploy.yml)

My portfolio and CV site, live at **[veronluceriano.dev](https://veronluceriano.dev)**.

It's a static site served from a private S3 bucket through CloudFront. Everything (bucket, CDN, TLS certificate and DNS) is defined in Terraform and deployed by GitHub Actions. Nothing is clicked together in a console, and no AWS keys are stored in GitHub.

## Architecture

```mermaid
flowchart LR
    visitor([Visitor]) -->|veronluceriano.dev| cf_dns[Cloudflare DNS<br/>DNS only]
    cf_dns --> cdn[CloudFront<br/>HTTPS, HTTP/2 + 3<br/>www → apex redirect]
    cdn -->|Origin Access Control| s3[(S3 bucket<br/>private)]
    acm[ACM certificate<br/>us-east-1] -.-> cdn

    dev([git push]) --> gha[GitHub Actions]
    gha -->|OIDC, short-lived credentials| role[IAM role]
    role --> tf[Terraform]
    tf --> cdn & s3 & acm & cf_dns
    gha -->|s3 sync + invalidation| s3
    tf <-->|remote state + lockfile| state[(S3 state bucket)]
```

| Piece | What it does |
|---|---|
| **S3** (`ap-southeast-2`) | Holds the site files. Public access is blocked; only this CloudFront distribution can read it, through Origin Access Control. |
| **CloudFront** | Serves the site over HTTPS with AWS's managed caching and security-headers policies. A CloudFront Function sends `www` to the apex with a 301, and missing pages get a custom 404. |
| **ACM** (`us-east-1`) | TLS certificate for the apex and `www`. CloudFront only accepts certificates from `us-east-1`, so this one resource lives there. |
| **Cloudflare DNS** | The domain's DNS. Terraform creates the certificate validation records and the CNAMEs to CloudFront, set to DNS only (no second proxy in front of CloudFront). |
| **GitHub Actions + OIDC** | The workflow signs in to AWS by assuming an IAM role with GitHub's OIDC token. The role only trusts this repo's `main` branch and its pull requests. |

## How a change gets deployed

1. **Pull request:** the workflow checks formatting, validates, and runs `terraform plan`. The plan summary appears on the run page. Nothing changes in AWS.
2. **Merge to `main`:** the same plan is applied, `src/` is synced to S3 (deleted files are removed), and the CloudFront cache is invalidated.

Runs never overlap, so two applies can't race each other.

## Repository layout

```
src/                 The site: index.html, 404.html, CV, favicon, robots.txt, sitemap.xml
infra/bootstrap/     One-time setup, run locally: state bucket and the GitHub Actions role
infra/site/          The site's infrastructure: S3, CloudFront, ACM, Cloudflare DNS
.github/workflows/   deploy.yml: plan on PRs, apply + deploy on main
```

## Setting it up from scratch

You need Terraform 1.10+, the AWS CLI with admin credentials, a domain on Cloudflare, and the GitHub CLI.

1. **Bootstrap (once, from your machine).** Creates the versioned, encrypted state bucket and the IAM role GitHub Actions uses. Its own state stays local, so keep `infra/bootstrap/terraform.tfstate` somewhere safe.
   ```bash
   cd infra/bootstrap
   terraform init
   terraform apply
   terraform output   # role ARN and backend settings
   ```
   If your AWS account already has the GitHub OIDC provider, set `create_github_oidc_provider = false` in a `terraform.tfvars`.

2. **Point the site stack at your values.** Put the bootstrap's backend settings in `infra/site/versions.tf`, the role ARN in `.github/workflows/deploy.yml`, and your domain in `infra/site/variables.tf`.

3. **Cloudflare token.** Create an API token with *Zone: Read* and *DNS: Edit*, limited to your zone, and save it as a repository secret:
   ```bash
   gh secret set CLOUDFLARE_API_TOKEN
   ```

4. **Open a pull request.** Check the plan, then merge. The first deploy takes 5–10 minutes, mostly certificate validation and CloudFront.

## Running the site locally

```bash
cd src
python -m http.server 8080 --bind 127.0.0.1
```

Then open <http://localhost:8080>.

## Notes

- **Why the site bucket isn't versioned:** git is the source of truth for the site, so rolling back means reverting a commit. The state bucket *is* versioned, because Terraform state only lives there.
- **Why DNS only instead of Cloudflare's proxy:** putting Cloudflare's CDN in front of CloudFront would mean two caches and two TLS hops, which makes caching and certificate problems harder to debug.
- **`www` handling:** both names are on the certificate and the distribution, and the CloudFront Function redirects `www` to the apex, so search engines see one address.
