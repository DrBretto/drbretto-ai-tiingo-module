#!/bin/bash

# Main Deployment Orchestration Script for drbretto.ai
# Coordinates deployment of infrastructure, frontends, and modules

set -e

# Default values
PROJECT_NAME="drbretto-ai"
DEPLOYMENT_TYPE=""
AWS_PROFILE="default"
AWS_REGION="us-east-1"
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENVIRONMENT="dev"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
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
    echo -e "${BLUE}[DEPLOY]${NC} $1"
}

print_step() {
    echo -e "${MAGENTA}[STEP]${NC} $1"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [DEPLOYMENT_TYPE] [OPTIONS]"
    echo ""
    echo "Deployment Types:"
    echo "  infrastructure        Deploy core infrastructure (storage, IAM)"
    echo "  frontend              Deploy frontend application"
    echo "  module                Deploy AI/ML module"
    echo "  full                  Deploy infrastructure + frontend + modules"
    echo ""
    echo "Options:"
    echo "  -p, --project-name    Project name (default: drbretto-ai)"
    echo "  --profile             AWS profile to use (default: default)"
    echo "  --region              AWS region (default: us-east-1)"
    echo "  --env                 Environment (default: dev; options: dev, prod)"
    echo ""
    echo "Frontend Options:"
    echo "  --frontend-name       Frontend project name (default: main-frontend)"
    echo "  --build-dir           Build directory for frontend (default: dist)"
    echo ""
    echo "Module Options:"
    echo "  --module-name         Module name (required for module deployment)"
    echo "  --runtime             Runtime environment (default: python3.9)"
    echo "  --memory              Memory allocation in MB (default: 1024)"
    echo "  --timeout             Function timeout in seconds (default: 30)"
    echo "  --source-dir          Source directory for module (default: src)"
    echo "  --handler             Lambda handler (default: index.handler)"
    echo ""
    echo "Infrastructure Options:"
    echo "  --storage             Deploy storage infrastructure"
    echo "  --iam                 Deploy IAM infrastructure"
    echo "  --all-infra           Deploy all infrastructure components"
    echo ""
    echo "General Options:"
    echo "  --dry-run             Show what would be deployed without executing"
    echo "  --verbose             Enable verbose output"
    echo "  -h, --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 infrastructure --all-infra --env dev"
    echo "  $0 frontend --frontend-name my-app --build-dir build"
    echo "  $0 module --module-name sentiment-analysis --runtime python3.10 --env dev"
    echo "  $0 full --frontend-name dashboard --module-name text-processor --env dev"
}

# Parse command line arguments
FRONTEND_NAME="main-frontend"
BUILD_DIR="dist"
MODULE_NAME=""
RUNTIME="python3.9"
MEMORY="1024"
TIMEOUT="30"
SOURCE_DIR="src"
HANDLER="index.handler"
DEPLOY_STORAGE=false
DEPLOY_IAM=false
DRY_RUN=false
VERBOSE=false

# Get deployment type
if [ $# -eq 0 ]; then
    show_usage
    exit 1
fi

DEPLOYMENT_TYPE="$1"
shift

while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--project-name)
            PROJECT_NAME="$2"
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
        --env)
            ENVIRONMENT="$2"
            shift 2
            ;;
        --frontend-name)
            FRONTEND_NAME="$2"
            shift 2
            ;;
        --build-dir)
            BUILD_DIR="$2"
            shift 2
            ;;
        --module-name)
            MODULE_NAME="$2"
            shift 2
            ;;
        --runtime)
            RUNTIME="$2"
            shift 2
            ;;
        --memory)
            MEMORY="$2"
            shift 2
            ;;
        --timeout)
            TIMEOUT="$2"
            shift 2
            ;;
        --source-dir)
            SOURCE_DIR="$2"
            shift 2
            ;;
        --handler)
            HANDLER="$2"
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
        --all-infra)
            DEPLOY_STORAGE=true
            DEPLOY_IAM=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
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

# Validate deployment type
case $DEPLOYMENT_TYPE in
    infrastructure|frontend|module|full)
        ;;
    *)
        print_error "Invalid deployment type: $DEPLOYMENT_TYPE"
        show_usage
        exit 1
        ;;

esac

# Function to execute command with dry-run support
execute_command() {
    local cmd="$1"
    local description="$2"

    if [ "$DRY_RUN" = true ]; then
        print_status "[DRY-RUN] Would execute: $description"
        print_status "[DRY-RUN] Command: $cmd"
        return 0
    fi

    print_step "$description"
    if [ "$VERBOSE" = true ]; then
        print_status "Executing: $cmd"
    fi

    eval "$cmd"

    if [ $? -ne 0 ]; then
        print_error "Failed: $description"
        exit 1
    fi

    print_status "Completed: $description"
}

# Function to deploy infrastructure
deploy_infrastructure() {
    print_header "Deploying Infrastructure"

    local infra_args="--project-name $PROJECT_NAME --env $ENVIRONMENT --profile $AWS_PROFILE --region $AWS_REGION"

    if [ "$DEPLOY_STORAGE" = true ]; then
        infra_args="$infra_args --storage"
    fi

    if [ "$DEPLOY_IAM" = true ]; then
        infra_args="$infra_args --iam"
    fi

    if [ "$DEPLOY_STORAGE" = false ] && [ "$DEPLOY_IAM" = false ]; then
        infra_args="$infra_args --all"
    fi

    execute_command \
        "$SCRIPTS_DIR/setup-infrastructure.sh $infra_args" \
        "Setting up infrastructure components"
}

# Function to deploy frontend
deploy_frontend() {
    print_header "Deploying Frontend: $FRONTEND_NAME"

    local frontend_args="--project-name $FRONTEND_NAME --build-dir $BUILD_DIR --profile $AWS_PROFILE --region $AWS_REGION"

    execute_command \
        "$SCRIPTS_DIR/deploy-frontend.sh $frontend_args" \
        "Deploying frontend application"
}

# Function to deploy module
deploy_module() {
    if [ -z "$MODULE_NAME" ]; then
        print_error "Module name is required for module deployment"
        exit 1
    fi

    print_header "Deploying Module: $MODULE_NAME"

    local module_args="--module-name $MODULE_NAME --runtime $RUNTIME --memory $MEMORY --timeout $TIMEOUT --source-dir $SOURCE_DIR --handler $HANDLER --env $ENVIRONMENT --profile $AWS_PROFILE --region $AWS_REGION"

    execute_command \
        "$SCRIPTS_DIR/deploy-module.sh $module_args" \
        "Deploying AI/ML module"
}

# Function to validate prerequisites
validate_prerequisites() {
    print_header "Validating Prerequisites"

    # Check if required scripts exist
    local required_scripts=("setup-infrastructure.sh" "deploy-frontend.sh" "deploy-module.sh" "aws-utils.sh")

    for script in "${required_scripts[@]}"; do
        if [ ! -f "$SCRIPTS_DIR/$script" ]; then
            print_error "Required script not found: $script"
            exit 1
        fi

        if [ ! -x "$SCRIPTS_DIR/$script" ]; then
            print_warning "Making $script executable"
            chmod +x "$SCRIPTS_DIR/$script"
        fi
    done

    # Validate AWS credentials
    execute_command \
        "$SCRIPTS_DIR/aws-utils.sh validate-credentials --profile $AWS_PROFILE --region $AWS_REGION" \
        "Validating AWS credentials"

    print_status "Prerequisites validated successfully"
}

# Function to show deployment summary
show_deployment_summary() {
    print_header "Deployment Summary"
    echo ""
    echo "=== Configuration ==="
    echo "Deployment Type: $DEPLOYMENT_TYPE"
    echo "Project Name: $PROJECT_NAME"
    echo "Environment: $ENVIRONMENT"
    echo "AWS Profile: $AWS_PROFILE"
    echo "AWS Region: $AWS_REGION"

    if [ "$DEPLOYMENT_TYPE" = "frontend" ] || [ "$DEPLOYMENT_TYPE" = "full" ]; then
        echo ""
        echo "=== Frontend Configuration ==="
        echo "Frontend Name: $FRONTEND_NAME"
        echo "Build Directory: $BUILD_DIR"
    fi

    if [ "$DEPLOYMENT_TYPE" = "module" ] || [ "$DEPLOYMENT_TYPE" = "full" ]; then
        echo ""
        echo "=== Module Configuration ==="
        echo "Module Name: $MODULE_NAME"
        echo "Runtime: $RUNTIME"
        echo "Memory: ${MEMORY}MB"
        echo "Timeout: ${TIMEOUT}s"
        echo "Source Directory: $SOURCE_DIR"
        echo "Handler: $HANDLER"
    fi

    if [ "$DEPLOYMENT_TYPE" = "infrastructure" ] || [ "$DEPLOYMENT_TYPE" = "full" ]; then
        echo ""
        echo "=== Infrastructure Configuration ==="
        echo "Deploy Storage: $DEPLOY_STORAGE"
        echo "Deploy IAM: $DEPLOY_IAM"
    fi

    echo ""
}

# Main deployment logic
print_header "Starting drbretto.ai Deployment"
print_status "Deployment type: $DEPLOYMENT_TYPE"

if [ "$DRY_RUN" = true ]; then
    print_warning "DRY RUN MODE - No actual deployments will be performed"
fi

show_deployment_summary

# Validate prerequisites
validate_prerequisites

# Execute deployment based on type
case $DEPLOYMENT_TYPE in
    infrastructure)
        deploy_infrastructure
        ;;
    frontend)
        deploy_frontend
        ;;
    module)
        deploy_module
        ;;
    full)
        print_header "Full Deployment - Infrastructure, Frontend, and Modules"

        # Deploy infrastructure first
        DEPLOY_STORAGE=true
        DEPLOY_IAM=true
        deploy_infrastructure

        # Deploy frontend
        deploy_frontend

        # Deploy module if specified
        if [ ! -z "$MODULE_NAME" ]; then
            deploy_module
        else
            print_warning "No module name specified, skipping module deployment"
        fi
        ;;
 esac

print_header "Deployment completed successfully!"
print_status "Use 'scripts/aws-utils.sh list-stacks' to view deployed resources"
print_status "Use 'scripts/aws-utils.sh whoami' to verify your AWS identity"