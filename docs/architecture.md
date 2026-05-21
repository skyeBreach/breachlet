---
title: Architecture
section: root
description: AWS infrastructure architecture for the pre-production deployment
---

## Overview

Breachlet runs on AWS using ECS Fargate for compute, RDS for PostgreSQL, and an
Application Load Balancer for HTTP routing. Terraform provisions all infrastructure.
GitLab CI builds and pushes the Docker image to ECR.

## Topology

```mermaid
graph TB
    Internet((Internet))

    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph Public["Public Subnets"]
            ALB["ALB<br/>HTTP :80"]
            NAT["NAT Gateway"]
        end

        subgraph Private["Private Subnets"]
            ECS["ECS Fargate<br/>breachlet-server<br/>:3000"]
            RDS["RDS PostgreSQL 17<br/>db.t4g.micro<br/>:5432"]
        end
    end

    ECR["ECR<br/>breachlet-server"]
    CW["CloudWatch<br/>Logs"]

    Internet --> ALB
    ALB --> ECS
    ECS --> RDS
    ECS --> NAT
    NAT --> ECR
    NAT --> CW
    ECR -.->|image pull| ECS
```

## Components

### VPC

A `/16` CIDR block split across two availability zones. Each zone has one public
subnet (for ALB and NAT Gateway) and one private subnet (for ECS tasks and RDS).
Route tables direct public traffic through the Internet Gateway and private traffic
through the NAT Gateway for outbound connectivity.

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
the ECS security group on port 5432.

Backups are retained for 7 days. A final snapshot is taken on teardown.

### ECR

One repository holds the `breachlet-server` Docker image. Image scanning is enabled
on push. GitLab CI tags images with both `latest` and the commit SHA.

### NAT Gateway

Provides outbound internet access for resources in the private subnets. ECS tasks
use it to pull images from ECR. A single NAT Gateway in one AZ keeps costs down.

## Security Groups

Traffic flows in one direction: internet to ALB to ECS to RDS.

- **ALB**: TCP 80 from 0.0.0.0/0
- **ECS**: TCP 3000 from ALB security group
- **RDS**: TCP 5432 from ECS security group

All groups allow unrestricted outbound. No other inbound rules exist.

## Deploy Flow

1. Push to `main` triggers GitLab CI
2. CI builds the Docker image and pushes to ECR
3. Run `scripts/deploy.sh` to apply Terraform changes
4. Run `scripts/deploy.sh --force-redeploy` to also pick up the new image

## File Layout

```text
Dockerfile                             Multi-stage Rust build
.dockerignore                          Build context exclusions
infra/terraform/main.tf                Provider, backend, locals
infra/terraform/vpc.tf                 VPC, subnets, routes, NAT, IGW
infra/terraform/security-groups.tf     ALB, ECS, RDS security groups
infra/terraform/alb.tf                 ALB, HTTP listener, target group
infra/terraform/ecs.tf                 Cluster, ECR, task def, service
infra/terraform/rds.tf                 Subnet group, param group, instance
infra/terraform/variables.tf           Input variables
infra/terraform/outputs.tf             ALB DNS, RDS endpoint, ECR URL
scripts/deploy.sh                       Terraform apply and ECS redeploy
.gitlab-ci.yml                          Lint and ECR push pipeline
```

## Cost Estimate (eu-west-2)

- RDS db.t4g.micro: ~12 GBP
- ECS Fargate (1 task): ~5 GBP
- NAT Gateway: ~28 GBP
- ALB: ~4 GBP
- S3 (state bucket): <1 GBP
- **Total: ~50 GBP**
