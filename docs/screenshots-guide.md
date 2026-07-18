# Screenshots to Capture: Secure Landing Zone

Save each as `docs/screenshots/01-NAME.png` (e.g. `docs/screenshots/01-terraform-plan.png`).

## Required screenshots

**01-terraform-plan.png**
- Run: `cd terraform && terraform plan`
- Capture: the summary line showing `Plan: 47 to add, 0 to change, 0 to destroy` (your count will vary). Don't capture the full plan, just the summary.
- Crop: terminal window only, no desktop background.

**02-terraform-apply-success.png**
- Run: `terraform apply` (after `terraform plan` succeeds)
- Capture: the green `Apply complete! Resources: 47 added, 0 changed, 0 destroyed.` line and the outputs block underneath.
- This is the proof shot. It belongs on Medium and LinkedIn.

**03-aws-console-vpc.png**
- Navigate: AWS Console → VPC → Your VPCs → click your landing zone VPC
- Capture: the VPC details panel showing CIDR, subnet count, and flow logs status. Make sure the VPC name (`landing-zone-vpc` or similar) is visible.
- Redact: account ID and any non-default resource IDs.

**04-cloudtrail-trail.png**
- Navigate: AWS Console → CloudTrail → Trails → your trail
- Capture: the trail detail showing "Multi-region trail: Yes", "Log file validation: Enabled", and the encryption KMS key ARN (with account ID redacted).

**05-cis-benchmark-pass.png** (the high-value one)
- Run: `prowler aws --severity high,critical -c cloudtrail_multi_region_enabled iam_password_policy_minimum_length iam_root_mfa_enabled kms_cmk_rotation_enabled` (whatever subset you want to demo)
- Capture: the Prowler output showing all PASS lines.
- This proves the landing zone is not just deployed but actually CIS-compliant.

## How to redact account IDs

The fastest approach is to open the screenshot in Preview (macOS), use the markup tool to draw a filled rectangle over the 12-digit account ID, label it `REDACTED`. Or use the Skitch app for a more polished look.

If you push raw screenshots to a public repo with account IDs visible, attackers can use them in enumeration scripts. Redact every time.

## What to put in the README

Embed the top 3-4 screenshots inline:

```markdown
## Proof it works

![Terraform apply](docs/screenshots/02-terraform-apply-success.png)

![CIS benchmark pass](docs/screenshots/05-cis-benchmark-pass.png)
```

Save the rest as supporting evidence linked from the architecture doc.
