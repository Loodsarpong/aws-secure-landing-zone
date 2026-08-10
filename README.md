# Secure AWS Landing Zone with Terraform

**Author:** Louis Oduro-Sarpong, CISA, Security+, AWS SAA
**Stack:** Terraform 1.7+, AWS (VPC, IAM, CloudTrail, KMS, S3), GitHub Actions

A production-grade AWS landing zone deployed entirely from code. Multi-AZ VPC with public and private subnets, locked-down security groups, encryption-by-default on every storage resource, a multi-region CloudTrail with log-file validation, and least-privilege IAM. Tears down with `terraform destroy`.

## Why this exists

Most cloud breaches trace to misconfiguration, not zero-days. A "secure by default" landing zone removes the most common foot-guns at the foundation layer so application teams inherit safe primitives instead of inventing them. This is what cloud security engineers actually ship.

## What's deployed

**Networking (VPC)**
- 1 VPC, /16 CIDR, in `us-west-2`
- 2 public subnets (one per AZ), `us-west-2a` and `us-west-2b`
- 2 private subnets (one per AZ)
- Internet Gateway, NAT Gateway, route tables
- VPC Flow Logs enabled to CloudWatch with a KMS-encrypted log group

**Identity (IAM)**
- One read-only `SecurityAuditor` role with the AWS-managed `SecurityAudit` and `ViewOnlyAccess` policies attached
- IAM password policy: 14 char min, complexity required, 90-day rotation
- No access keys created by this module; everything uses roles

**Logging (CloudTrail)**
- One multi-region trail, log file validation enabled
- Dedicated S3 bucket: SSE-KMS encrypted, versioning on, public access blocked, lifecycle to Glacier at 90 days
- CloudWatch Logs integration for real-time alerting hooks

**Encryption (KMS)**
- Customer-managed KMS key with automatic annual rotation
- Used by CloudTrail, VPC flow logs, and S3 buckets

**Network security (Security Groups)**
- Default SG locked to deny-all
- Bastion SG: SSH (22) only from author's home IP
- Application SG: 443 only from VPC CIDR

## Architecture

```
                              Internet
                                 │
                          ┌──────┴──────┐
                          │  Internet   │
                          │   Gateway   │
                          └──────┬──────┘
                                 │
                ┌────────────────┴────────────────┐
                │                                 │
         ┌──────┴─────┐                    ┌──────┴─────┐
         │ Public AZ-A │                   │ Public AZ-B │
         │ 10.0.1.0/24 │                   │ 10.0.2.0/24 │
         └──────┬─────┘                    └─────────────┘
                │
         ┌──────┴─────┐ NAT Gateway
         │            │
         ▼            ▼
   ┌──────────┐  ┌──────────┐
   │Private AZ-A│  │Private AZ-B│
   │10.0.11.0/24│  │10.0.12.0/24│
   └──────────┘  └──────────┘

   ┌──────────────────────────────────────────┐
   │ CloudTrail (multi-region) ──► S3 (KMS)   │
   │ VPC Flow Logs ───────────────► CloudWatch│
   │ KMS Customer Key (rotated annually)      │
   └──────────────────────────────────────────┘
```

## Quickstart

Prereqs: Terraform 1.7+, AWS CLI configured, an IAM principal with admin (locally; landing zone is least-priv).

```bash
git clone https://github.com/Loodsarpong/aws-secure-landing-zone
cd aws-secure-landing-zone/terraform
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set region, allowed_ssh_cidr
terraform init
terraform plan
terraform apply
```

Tear it down:

```bash
terraform destroy
```

## CIS Benchmark coverage

This landing zone is designed to pass these CIS AWS Foundations Benchmark v3.0 controls out of the box:

| Control | Topic | How this landing zone satisfies it |
|---|---|---|
| 1.8 | IAM password policy | `aws_iam_account_password_policy` resource |
| 2.1.1 | S3 bucket encryption | `aws_s3_bucket_server_side_encryption_configuration` on every bucket |
| 2.1.2 | S3 public access block | Account-level block enabled |
| 3.1 | CloudTrail enabled in all regions | `is_multi_region_trail = true` |
| 3.2 | CloudTrail log file validation | `enable_log_file_validation = true` |
| 3.4 | CloudTrail logs encrypted with KMS | `kms_key_id` set on trail |
| 3.7 | KMS key rotation enabled | `enable_key_rotation = true` |
| 3.9 | VPC flow logging enabled | `aws_flow_log` resource per VPC |
| 5.1 | Default SG restricts all traffic | Explicit deny-all on default SG |

## Cost

Estimated $8 to $15 per month with no application workload running, driven mainly by the NAT Gateway. Destroy when not in use.

## Limitations / future work

- Single region (`us-west-2`). Multi-region requires provider aliasing; documented in `docs/multi-region.md`.
- No AWS Organizations integration. Single-account landing zone only.
- Doesn't enable Security Hub or AWS Config; those incur per-resource costs and are tracked in the companion `lambda-auto-remediation` project.

## Repo layout

```
terraform/
  main.tf              # provider, backend
  vpc.tf               # VPC, subnets, IGW, NAT, route tables
  iam.tf               # roles, policies, password policy
  cloudtrail.tf        # multi-region trail + S3 bucket
  kms.tf               # customer-managed key
  security-groups.tf   # default-deny + named SGs
  flow-logs.tf         # VPC flow logs
  variables.tf
  outputs.tf
  terraform.tfvars.example
docs/
  cis-mapping.md       # full CIS control → resource mapping
  multi-region.md      # how to extend to multi-region
  validate.md          # how to verify with Prowler
evidence/
  baseline-audit.png   # Prowler scan before landing zone (placeholder for screenshot)
  post-deploy-audit.png # Prowler scan after landing zone (placeholder)
```

## Proof it works

Deployed live in a sandbox AWS account on 18 July 2026. All 37 resources came up cleanly, the CIS-relevant Prowler checks passed 100%, and `terraform destroy` cleanly reversed everything to zero AWS spend.

**1. Terraform init and caller identity verification**

![Terraform init and caller identity](docs/screenshots/01-terraform-init.png)

**2. Terraform plan: 37 resources to add**

![Terraform plan](docs/screenshots/02-terraform-plan.png)

**3. Terraform apply complete with outputs**

![Terraform apply success](docs/screenshots/03-terraform-apply-success.png)

**4. Key resources deployed**

![Apply summary table](docs/screenshots/04-apply-summary-table.png)

**5. Prowler scan: 100% pass on CloudTrail, IAM, and KMS**

![Prowler 100% pass](docs/screenshots/06-prowler-100pct-pass.png)

**6. Clean teardown: 37 resources destroyed, zero cost carryover**

![Terraform destroy complete](docs/screenshots/05-terraform-destroy-complete.png)

## License

MIT. Use it, fork it, ship it.
