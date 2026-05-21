---
title: Architecture
section: root
description: AWS infrastructure architecture for the pre-production deployment
---

## Overview

Breachlet runs on AWS using ECS Fargate for compute, RDS for PostgreSQL, and an
Application Load Balancer for HTTP routing. Terraform provisions infrastructure,
Ansible configures it. GitLab CI builds and pushes the Docker image to ECR.

## Topology

```mermaid
graph TB
    Internet((Internet))

    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph Public["Public Subnets"]
            ALB["ALB<br/>HTTP :80"]
            NAT["NAT Gateway"]
            Bastion["Bastion EC2<br/>t4g.micro<br/>SSH :22"]
        end

        subgraph Private["Private Subnets"]
            ECS["ECS Fargate<br/>breachlet-server<br/>:3000"]
            RDS["RDS PostgreSQL 17<br/>db.t4g.micro<br/>:5432"]
        end
    end

    ECR["ECR<br/>breachlet-server"]
    CW["CloudWatch<br/>Logs"]

    Internet --> ALB
    Internet -->|"SSH"| Bastion
    ALB --> ECS
    ECS --> RDS
    Bastion -->|"psql"| RDS
    ECS --> NAT
    Bastion --> NAT
    NAT --> ECR
    NAT --> CW
    ECR -.->|image pull| ECS
```

## Components

### VPC

A `/16` CIDR block split across two availability zones. Each zone has one public
subnet (for ALB, NAT Gateway, and bastion) and one private subnet (for ECS tasks and
RDS). Route tables direct public traffic through the Internet Gateway and private
traffic through the NAT Gateway for outbound connectivity.

### Application Load Balancer

The ALB sits in the public subnets and accepts HTTP traffic on port 80. It forwards
requests to the ECS target group on port 3000. Health checks hit `/health` every 30
seconds and expect a 200 response.

### ECS Fargate

A single ECS task runs the `breachlet-server` container on the smallest Fargate
allocation (0.25 vCPU, 512 MB). The task uses `awsvpc` networking mode and sits in
the private subnets. Container logs go to CloudWatch with a 7 day retention period.

The task definition injects environment variables with the `BREACHLET__` prefix that
the Rust config crate reads. Database credentials come from a Terraform variable
and are marked sensitive.

### RDS PostgreSQL 17

A single-AZ `db.t4g.micro` instance with 20 GB gp3 storage (auto-scaling to 100 GB).
A custom parameter group enables the `pg_cron` extension via
`shared_preload_libraries`. The instance has no public IP and is only reachable from
the ECS and bastion security groups on port 5432.

Backups are retained for 7 days. A final snapshot is taken on teardown.

### ECR

One repository holds the `breachlet-server` Docker image. Image scanning is enabled
on push. GitLab CI tags images with both `latest` and the commit SHA.

### NAT Gateway

Provides outbound internet access for resources in the private subnets. ECS tasks
use it to pull images from ECR. A single NAT Gateway in one AZ keeps costs down.

### Bastion EC2

A `t4g.micro` Amazon Linux 2023 instance in the public subnet. It is the only
machine with direct network access to RDS, used for database admin and SSH
tunnelling. Ansible configures it after Terraform creates it: package updates,
PostgreSQL client install, and SSH hardening.

An SSM instance profile is attached so AWS Systems Manager can reach the instance
even if SSH access is lost.

## Terraform and Ansible Split

Terraform provisions infrastructure (VPC, RDS, ECS, EC2). Ansible configures what
runs on that infrastructure (packages, SSH settings, database extensions). This
split avoids mixing declarative resource creation with imperative configuration
steps, and makes each tool do what it is best at.

```text
Terraform applies  ->  Infrastructure exists
Ansible configures  ->  Bastion hardened, extensions created, deploy pushed
```

## Security Groups

Traffic flows in one direction: internet to ALB to ECS to RDS. The bastion is the
only other path into RDS.

- **ALB**: TCP 80 from 0.0.0.0/0
- **ECS**: TCP 3000 from ALB security group
- **RDS**: TCP 5432 from ECS security group and bastion security group
- **Bastion**: TCP 22 from trusted CIDRs only

All groups allow unrestricted outbound. No other inbound rules exist.

## Deploy Flow

1. Push to `main` triggers GitLab CI
2. CI builds the Docker image and pushes to ECR
3. `ansible-playbook playbooks/deploy.yml` applies Terraform and rolls out the new image
4. `ansible-playbook playbooks/bastion.yml` configures the bastion host
5. `ansible-playbook playbooks/rds-setup.yml` enables pg_cron on RDS

## File Layout

```text
Dockerfile                                     Multi-stage Rust build
.dockerignore                                  Build context exclusions
infra/terraform/main.tf                        Provider, backend, module composition
infra/terraform/variables.tf                   Root-level input variables
infra/terraform/outputs.tf                     Root-level outputs
infra/terraform/modules/vpc/                   VPC, subnets, routes, NAT, IGW
infra/terraform/modules/security_groups/       ALB, ECS, RDS, bastion SGs
infra/terraform/modules/alb/                   ALB, HTTP listener, target group
infra/terraform/modules/ecs/                   Cluster, ECR, task def, service
infra/terraform/modules/rds/                   Subnet group, param group, instance
infra/terraform/modules/bastion/               EC2 instance, key pair, IAM role
infra/ansible/ansible.cfg                      Ansible configuration
infra/ansible/inventory.ini                    Static host inventory
infra/ansible/group_vars/bastion.yml           Bastion group variables
infra/ansible/playbooks/bastion.yml            Bastion configuration (hardening, psql)
infra/ansible/playbooks/deploy.yml            Full deploy (TF apply, ECS update, smoke test)
infra/ansible/playbooks/rds-setup.yml          RDS post-provisioning (pg_cron extension)
scripts/deploy.sh                               Bash deploy script (alternative to Ansible)
.gitlab-ci.yml                                  Lint and ECR push pipeline
```

## Cost Estimate (eu-west-2)

- RDS db.t4g.micro: ~12 GBP
- ECS Fargate (1 task): ~5 GBP
- Bastion t4g.micro: ~7 GBP
- NAT Gateway: ~28 GBP
- ALB: ~4 GBP
- S3 (state bucket): <1 GBP
- **Total: ~57 GBP**
