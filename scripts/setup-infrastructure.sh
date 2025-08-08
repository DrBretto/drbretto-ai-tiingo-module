#!/bin/bash

# Infrastructure Setup Script for drbretto.ai
# Sets up core infrastructure components using AWS SAM templates

set -e

# Default values
PROJECT_NAME="drbretto-ai"
DEPLOY_STORAGE=false
DEPLOY_IAM=false
STORAGE_TEMPLATE="sam/templates/storage.yaml"
IAM_TEMPLATE="sam/templates/iam.yaml"
AWS_PROFILE="default"
AWS_REGION="us-east-1"
ENVIRONMENT="dev"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}[SETUP]${NC} $1"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -p, --project-name    Project name (default: drbretto-ai)"
    echo "  --storage             Deploy storage infrastructure"
    echo "  --iam                 Deploy IAM roles and policies"
    echo "  --all                 Deploy all infrastructure components"
    echo "  --storage-template    Storage SAM template file (default: sam/templates/storage.yaml)"
    echo "  --iam-template        IAM SAM template file (default: sam/templates/iam.yaml)"
    echo "  --env                 Environment (default: dev; options: dev, prod)"
    echo "  --profile             AWS profile to use (default: default)"
    echo "  --region              AWS region (default: us-east-1)"
    echo "  -h, --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --all --env dev                      # Deploy all infrastructure"
    echo "  $0 --storage --iam --env prod           # Deploy storage and IAM"
    echo "  $0 --storage --project-name my-app      # Deploy only storage for my-app"
    echo "  $0 --iam --profile personal             # Deploy IAM with personal profile"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--project-name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        --storage)
            DEPLOY_STORAGE=true
            shift
            ;;
        --iam)
            DEPLOY_IAM=true
            shift
            ;;
        --all)
            DEPLOY_STORAGE=true
            DEPLOY_IAM=true
            shift
            ;;
        --storage-template)
            STORAGE_TEMPLATE="$2"
            shift 2
            ;;
        --iam-template)
            IAM_TEMPLATE="$2"
            shift 2
            ;;
        --env)
            ENVIRONMENT="$2"
            shift 2
            ;;
        --profile)
            AWS_PROFILE="$2"
            shift 2
            ;;
        --region)
            AWS_REGION="$2"
            shift 2
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Check if at least one deployment option is selected
if [ "$DEPLOY_STORAGE" = false ] && [ "$DEPLOY_IAM" = false ]; then
    print_error "Please specify at least one infrastructure component to deploy"
    show_usage
    exit 1
fi

print_header "Starting infrastructure setup for project: $PROJECT_NAME"
print_status "Environment: $ENVIRONMENT"
print_status "Using AWS profile: $AWS_PROFILE"
print_status "Using AWS region: $AWS_REGION"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    print_error "AWS CLI is not installed"
    exit 1
fi

# Check if SAM CLI is installed
if ! command -v sam &> /dev/null; then
    print_error "SAM CLI is not installed"
    exit 1
fi

# Validate AWS credentials
print_status "Validating AWS credentials..."
if ! aws sts get-caller-identity --profile "$AWS_PROFILE" &> /dev/null; then
    print_error "Invalid AWS credentials for profile: $AWS_PROFILE"
    exit 1
fi

# Function to deploy a SAM template
deploy_template() {
    local template_file=$1
    local stack_name=$2
    local component_name=$3

    print_header "Deploying $component_name infrastructure..."

    # Check if template exists
    if [ ! -f "$template_file" ]; then
        print_error "Template file '$template_file' does not exist"
        return 1
    fi

    # Build the SAM application
    print_status "Building SAM application for $component_name..."
    sam build \
        --template-file "$template_file" \
        --profile "$AWS_PROFILE"

    if [ $? -ne 0 ]; then
        print_error "SAM build failed for $component_name"
        return 1
    fi

    # Deploy the SAM application
    print_status "Deploying $component_name stack: $stack_name"
    sam deploy \
        --template-file "$template_file" \
        --stack-name "$stack_name" \
        --parameter-overrides Environment="$ENVIRONMENT" \
        --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
        --no-confirm-changeset \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"

    if [ $? -ne 0 ]; then
        print_error "SAM deployment failed for $component_name"
        return 1
    fi

    print_status "$component_name deployment completed successfully"
    return 0
}

# Function to get stack outputs
get_stack_outputs() {
    local stack_name=$1
    local component_name=$2

    print_status "Getting $component_name stack outputs..."

    local outputs=$(aws cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --query 'Stacks[0].Outputs' \
        --output table \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION" 2>/dev/null)

    if [ $? -eq 0 ] && [ ! -z "$outputs" ]; then
        echo "$outputs"
    else
        print_warning "No outputs found for $component_name stack"
    fi
}

# Deploy storage infrastructure
if [ "$DEPLOY_STORAGE" = true ]; then
    STORAGE_STACK_NAME="${PROJECT_NAME}-storage"
    if deploy_template "$STORAGE_TEMPLATE" "$STORAGE_STACK_NAME" "Storage"; then
        echo ""
        echo "=== Storage Infrastructure Outputs ==="
        get_stack_outputs "$STORAGE_STACK_NAME" "Storage"
        echo ""
    else
        print_error "Storage deployment failed"
        exit 1
    fi
fi

# Deploy IAM infrastructure
if [ "$DEPLOY_IAM" = true ]; then
    IAM_STACK_NAME="${PROJECT_NAME}-iam"
    if deploy_template "$IAM_TEMPLATE" "$IAM_STACK_NAME" "IAM"; then
        echo ""
        echo "=== IAM Infrastructure Outputs ==="
        get_stack_outputs "$IAM_STACK_NAME" "IAM"
        echo ""
    else
        print_error "IAM deployment failed"
        exit 1
    fi
fi

print_header "Infrastructure setup completed successfully!"
echo ""
echo "=== Setup Summary ==="
echo "Project Name: $PROJECT_NAME"
echo "Environment: $ENVIRONMENT"
echo "AWS Profile: $AWS_PROFILE"
echo "AWS Region: $AWS_REGION"

echo ""
print_status "Your infrastructure is now ready for application deployments"
print_status "You can now use deploy-frontend.sh and deploy-module.sh to deploy applications"