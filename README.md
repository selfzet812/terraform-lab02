# AWS Infrastructure with Terraform (Django + PostgreSQL)

Modular two-layer AWS infrastructure provisioned with Terraform: reusable `vpc` and `app` modules, isolated remote states in S3 for `network` and `app` layers, and exported instance outputs consumed dynamically by Ansible.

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

- **Modular design:** infrastructure resources are encapsulated inside `modules/vpc` and `modules/app`, while `network/` and `app/` act as thin deployment layers with independent S3 remote states.
- **Networking:** both instances run in a public subnet (`10.0.1.0/24`) with auto-assigned public IPv4 addresses and route `0.0.0.0/0` via the Internet Gateway.
- **Network isolation:** `postgres` security group restricts port `5432` strictly to the `django` security group (`referenced_security_group_id`) and port `22` to `admin_ip_cidr` (`0.0.0.0/0` is blocked by variable validation).
- **Decoupled storage lifecycle:** PostgreSQL data disk is managed as a standalone `aws_ebs_volume` + `aws_volume_attachment`, pinned to `subnet_az` passed from the network remote state so deleting or replacing the EC2 instance does not destroy the volume.
- **IAM Least Privilege:** both instances attach an IAM Instance Profile with `CloudWatchAgentServerPolicy` (no static AWS access keys on hosts).
- **Separation of concerns:** Terraform provisions infrastructure only (no `user_data`); OS packages, EBS filesystem formatting/mounting (`/var/lib/postgresql`), PostgreSQL, Django, uWSGI, and Nginx SSL are configured afterward by Ansible reading `terraform output -json`.

## Repository layout

```text
.
├── bootstrap/                  # standalone S3 bucket for remote state (local state)
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   └── outputs.tf
├── modules/
│   ├── vpc/                    # reusable VPC module (VPC, public subnets, IGW, route table)
│   │   ├── versions.tf
│   │   ├── variables.tf
│   │   ├── main.tf
│   │   └── outputs.tf
│   └── app/                    # reusable App module (Ubuntu AMI, SGs, IAM, EC2s, EBS)
│       ├── versions.tf
│       ├── variables.tf
│       ├── data.tf
│       ├── security_groups.tf
│       ├── iam.tf
│       ├── ec2.tf
│       └── outputs.tf
├── network/                    # layer 1: instantiates modules/vpc (remote S3 state)
│   ├── backend.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   └── outputs.tf
└── app/                        # layer 2: reads network state & instantiates modules/app (remote S3 state)
    ├── backend.tf
    ├── providers.tf
    ├── versions.tf
    ├── variables.tf
    ├── data.tf                 # terraform_remote_state.network lookup
    ├── main.tf                 # module "app" invocation
    └── outputs.tf              # re-exports module.app outputs for Ansible dynamic inventory
```

## Modules

### `modules/vpc`

**Inputs**

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | n/a | Name prefix and `Name` tag |
| `cidr` | `string` | n/a | VPC CIDR block |
| `public_subnets` | `map(object({ cidr = string, az = string }))` | n/a | Public subnets keyed by name |

**Outputs:** `vpc_id`, `public_subnet_ids`, `public_subnet_azs`.

### `modules/app`

**Inputs**

| Name | Type | Default | Description |
|---|---|---|---|
| `vpc_id` | `string` | n/a | Target VPC ID |
| `subnet_id` | `string` | n/a | Target public subnet ID for EC2 instances |
| `subnet_az` | `string` | n/a | Availability Zone for standalone PostgreSQL EBS volume |
| `admin_ip_cidr` | `string` | n/a | Admin IPv4 CIDR (`/32`) allowed to SSH to PostgreSQL (`!= 0.0.0.0/0`) |
| `key_name` | `string` | n/a | Existing AWS EC2 Key Pair name |
| `instance_type` | `string` | `"t3.small"` | EC2 instance type for Django and PostgreSQL |
| `postgres_ebs_size` | `number` | `20` | Size in GiB for standalone `gp3` encrypted PostgreSQL EBS volume |

**Outputs:** `django_public_ip`, `django_private_ip`, `django_instance_id`, `postgres_public_ip`, `postgres_private_ip`, `postgres_instance_id`, `postgres_ebs_volume_id`, `postgres_ebs_az`, `postgres_ebs_volume_device_name`, `django_security_group`, `postgres_security_group`, `ec2_iam_role_arn`, `ec2_iam_instance_profile_name`.

## Remote state

`network/` and `app/` store isolated state files in S3 (`network/terraform.tfstate` and `app/terraform.tfstate`) with:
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

Inspect outputs consumed by Ansible:

```bash
terraform output -json
```

## Teardown

Destroy layers in reverse dependency order (`bootstrap/` is kept while remote state storage is needed):

```bash
cd app && terraform destroy
cd ../network && terraform destroy
```
