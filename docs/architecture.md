# Architecture: Secure Landing Zone

The diagram below renders natively on GitHub.

```mermaid
flowchart TB
    subgraph AWS["AWS Account"]
        subgraph VPC["VPC 10.0.0.0/16 with flow logs"]
            subgraph Public["Public subnets (3 AZs)"]
                IGW[Internet Gateway]
                NAT1[NAT Gateway AZ-a]
                NAT2[NAT Gateway AZ-b]
                NAT3[NAT Gateway AZ-c]
            end
            subgraph PrivApp["Private app subnets (3 AZs)"]
                APP[Application tier]
            end
            subgraph PrivData["Private data subnets (3 AZs)"]
                DB[Data tier, no NAT route]
            end
        end
        subgraph SecBaseline["Account-level security baseline"]
            CT[CloudTrail multi-region trail with log file validation]
            KMS[Customer-managed KMS keys, automatic rotation on]
            S3LOGS[Logs S3 bucket, encrypted, public access blocked]
            FLOWLOGS[VPC Flow Logs to CloudWatch]
        end
        subgraph IAM["IAM baseline"]
            ROLES[Least-priv roles, no wildcard policies]
            PWPOLICY[Strong password policy]
            ANALYZER[IAM Access Analyzer]
        end
    end

    IGW --> Public
    Public -->|egress only| NAT1
    PrivApp -->|via NAT| NAT1
    PrivData -.->|no internet route| PrivApp
    CT --> S3LOGS
    FLOWLOGS --> S3LOGS
    KMS -.encrypts.-> S3LOGS
    KMS -.encrypts.-> CT
    ANALYZER -.scans.-> ROLES

    classDef sec fill:#0a3d62,stroke:#fff,color:#fff
    classDef net fill:#1e3799,stroke:#fff,color:#fff
    classDef iam fill:#6F1E51,stroke:#fff,color:#fff
    class CT,KMS,S3LOGS,FLOWLOGS sec
    class IGW,NAT1,NAT2,NAT3,APP,DB net
    class ROLES,PWPOLICY,ANALYZER iam
```

## Design choices, briefly

- **Three-tier subnet pattern** (public, private-app, private-data). The data tier has no route to a NAT gateway, so even compromised database instances cannot exfiltrate over the open internet.
- **Three AZs** for production-grade availability without inflating cost meaningfully.
- **Default-deny security group** as the VPC default. Every workload must opt into ingress explicitly.
- **CloudTrail with log file validation** so tampering is detectable, not just discouraged.
- **Customer-managed KMS keys** with automatic rotation, not AWS-managed, because they are auditable per-action via CloudTrail.
- **IAM Access Analyzer** runs continuously and flags any role with cross-account or public exposure.

## What this gives you

- CIS AWS Foundations Level 1 baseline for VPC, IAM, CloudTrail, and KMS sections in a single `terraform apply`.
- Reproducible: tear down and redeploy in any region.
- Cost: about $10/month for the NAT gateway hours and CloudTrail data events. Demo accounts can be torn down between sessions.
