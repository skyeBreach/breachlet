#!/usr/bin/env bash
# ==================================================================================================================== #
# scripts/deploy.sh - Deploy
#
# Applies Terraform infrastructure and forces an ECS service redeploy to pick up the
# latest container image from ECR.
# ==================================================================================================================== #
# Defaults

set -euo pipefail

REGION="eu-west-2"
ENVIRONMENT="preprod"
TERRAFORM_DIR="infra/terraform"
FORCE_REDEPLOY=false

# ==================================================================================================================== #
# Args

usage() {
    echo "Usage: $0 [--force-redeploy] [--region REGION] [--environment ENV]"
    echo ""
    echo "Options:"
    echo "  --force-redeploy  Force a new ECS deployment after Terraform apply"
    echo "  --region          AWS region (default: eu-west-2)"
    echo "  --environment     Environment name (default: preprod)"
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --force-redeploy)
            FORCE_REDEPLOY=true
            shift
            ;;
        --region)
            REGION="$2"
            shift 2
            ;;
        --environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        -h | --help)
            usage
            ;;
        *)
            echo "Unknown argument: $1"
            usage
            ;;
    esac
done

# ==================================================================================================================== #
# Terraform Apply

echo "Applying Terraform in ${TERRAFORM_DIR}..."

terraform -chdir="${TERRAFORM_DIR}" init
terraform -chdir="${TERRAFORM_DIR}" apply -auto-approve \
    -var="region=${REGION}" \
    -var="environment=${ENVIRONMENT}"

# ==================================================================================================================== #
# ECS Redeploy

if [[ "${FORCE_REDEPLOY}" == true ]]; then
    CLUSTER=$(terraform -chdir="${TERRAFORM_DIR}" output -raw ecs_cluster_name)
    SERVICE=$(terraform -chdir="${TERRAFORM_DIR}" output -raw ecs_service_name)

    echo "Forcing new deployment on ${CLUSTER}/${SERVICE}..."
    aws ecs update-service \
        --cluster "${CLUSTER}" \
        --service "${SERVICE}" \
        --force-new-deployment \
        --region "${REGION}"

    echo "Waiting for service to stabilize..."
    aws ecs wait services-stable \
        --cluster "${CLUSTER}" \
        --services "${SERVICE}" \
        --region "${REGION}"

    echo "Deployment complete."
fi

echo "Done."