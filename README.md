# AWS Infrastructure with Terraform (Django + PostgreSQL)

Layered AWS infrastructure provisioned with Terraform for a two-host setup (Django in Docker + standalone PostgreSQL with a dedicated EBS data volume), designed to hand off host configuration to Ansible.

## Architecture

```mermaid
flowchart TB
    Admin(("Admin SSH")) -- "TCP :22 (admin_ip_cidr)" --> PG
    Internet(("Internet")) --> IGW
    subgraph VPC["VPC 10.0.0.0/16 (eu-central-1)"]
        IGW["Internet Gateway"]
        subgraph Public["Public Subnet 10.0.1.0/24 (eu-central-1a)"]
            Django["EC2: Django (t3.small)<br/>Ubuntu 24.04 LTS<br/>SG: django"]
            PG["EC2: PostgreSQL (t3.small)<br/>Ubuntu 24.04 LTS<br/>SG: postgres"]
            EBS[("EBS Volume (gp3, 20 GiB)<br/>Encrypted, /dev/sdf")]
        end
    end
    IGW --> Django
    Django -- "TCP :5432 (from django SG only)" --> PG
    PG --- EBS
```

- Both instances run in a single public subnet (`10.0.1.0/24`) with auto-assigned public IPv4 addresses and route `0.0.0.0/0` via the Internet Gateway.
- `postgres` security group restricts port `5432` strictly to the `django` security group (`referenced_security_group_id`) and port `22` to `admin_ip_cidr` (`0.0.0.0/0` is rejected by variable validation).
- PostgreSQL data disk is managed as a standalone `aws_ebs_volume` + `aws_volume_attachment`, pinned to the subnet AZ from remote state so its lifecycle is independent of the EC2 instance.
- Both instances use an IAM Instance Profile with `CloudWatchAgentServerPolicy` (no static AWS credentials on hosts).
- Terraform provisions infrastructure only (no `user_data`); Docker, Gunicorn, Django, PostgreSQL, and `/var/lib/postgresql` filesystem mounting are configured afterward via Ansible using Terraform outputs.

## Repository layout

```text
.
├── bootstrap/          # standalone S3 bucket for remote state (local state)
├── modules/
│   └── vpc/            # reusable VPC module (VPC, public subnets, IGW, routes)
├── network/            # layer 1: VPC & subnet deployment (remote S3 state)
└── app/                # layer 2: SGs, IAM, EC2 instances, EBS volume (remote S3 state)
    ├── backend.tf
    ├── providers.tf
    ├── versions.tf
    ├── variables.tf
    ├── data.tf         # network remote state + Ubuntu 24.04 LTS AMI lookup
    ├── locals.tf
    ├── security_groups.tf
    ├── iam.tf
    ├── ec2.tf          # Django EC2, PostgreSQL EC2, EBS volume + attachment
    └── outputs.tf      # IPs and resource IDs for Ansible inventory
```

## Remote state

`network/` and `app/` store separate state files in S3 (`network/terraform.tfstate` and `app/terraform.tfstate`) with:
- Bucket versioning enabled
- Server-side encryption (`AES256` + S3 Bucket Key)
- Public access blocked and `BucketOwnerEnforced` ownership
- Native S3 state locking (`use_lockfile = true`)

Authentication uses an AWS CLI profile (`var.aws_profile`).

## Usage

### 1. Bootstrap state bucket (once)

```bash
cd bootstrap
terraform init
terraform apply
```

### 2. Network layer

```bash
cd ../network
terraform init
terraform validate
terraform apply
```

### 3. Application layer

Set `admin_ip_cidr` (`<your_ip>/32`) and `key_name` in `app/terraform.tfvars`, then apply:

```bash
cd ../app
terraform init
terraform validate
terraform apply
```

Inspect outputs for Ansible:

```bash
terraform output
```

## Teardown

Destroy layers in reverse dependency order (`bootstrap/` is kept while remote state storage is needed):

```bash
cd app && terraform destroy
cd ../network && terraform destroy
```
