#!/bin/bash

# Module Deployment Script for drbretto.ai
# Deploys AI/ML modules as Lambda functions using AWS SAM

set -e

# Default values
MODULE_NAME=""
RUNTIME_ENVIRONMENT="python3.9"
MEMORY_SIZE="1024"
TIMEOUT="30"
SOURCE_DIR="src"
TEMPLATE_FILE="sam/templates/module.yaml"
STACK_NAME=""
AWS_PROFILE="default"
AWS_REGION="us-east-1"
ENVIRONMENT="dev"
HANDLER="index.handler"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -m, --module-name     Module name (required)"
    echo "  -r, --runtime         Runtime environment (default: python3.9)"
    echo "                        Options: python3.8, python3.9, python3.10, nodejs18.x, nodejs20.x"
    echo "  --memory              Memory allocation in MB (default: 1024)"
    echo "                        Options: 128, 256, 512, 1024, 2048, 3072, 4096, 5120, 6144, 7168, 8192, 9216, 10240"
    echo "  --timeout             Function timeout in seconds (default: 30, max: 900)"
    echo "  -s, --source-dir      Source directory containing module code (default: src)"
    echo "  --handler             Lambda handler (default: index.handler)"
    echo "  -t, --template        SAM template file (default: sam/templates/module.yaml)"
    echo "  --stack-name          CloudFormation stack name (default: drbretto-ai-{module-name}-module)"
    echo "  --env                 Environment name (default: dev; options: dev, prod)"
    echo "  --profile             AWS profile to use (default: default)"
    echo "  --region              AWS region (default: us-east-1)"
    echo "  -h, --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --module-name sentiment-analysis"
    echo "  $0 -m image-classifier -r python3.10 --memory 2048 --timeout 60"
    echo "  $0 -m text-processor --runtime nodejs18.x --env dev --profile personal"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -m|--module-name)
            MODULE_NAME="$2"
            shift 2
            ;;
        -r|--runtime)
            RUNTIME_ENVIRONMENT="$2"
            shift 2
            ;;
        --memory)
            MEMORY_SIZE="$2"
            shift 2
            ;;
        --timeout)
            TIMEOUT="$2"
            shift 2
            ;;
        -s|--source-dir)
            SOURCE_DIR="$2"
            shift 2
            ;;
        --handler)
            HANDLER="$2"
            shift 2
            ;;
        -t|--template)
            TEMPLATE_FILE="$2"
            shift 2
            ;;
        --stack-name)
            STACK_NAME="$2"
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

# Validate required parameters
if [ -z "$MODULE_NAME" ]; then
    print_error "Module name is required"
    show_usage
    exit 1
fi

# Set default stack name if not provided
if [ -z "$STACK_NAME" ]; then
    STACK_NAME="drbretto-ai-${MODULE_NAME}-module"
fi

# Validate runtime environment
case $RUNTIME_ENVIRONMENT in
    python3.8|python3.9|python3.10|nodejs18.x|nodejs20.x)
        ;;
    *)
        print_error "Invalid runtime environment: $RUNTIME_ENVIRONMENT"
        show_usage
        exit 1
        ;;

esac

# Validate memory size
case $MEMORY_SIZE in
    128|256|512|1024|2048|3072|4096|5120|6144|7168|8192|9216|10240)
        ;;
    *)
        print_error "Invalid memory size: $MEMORY_SIZE"
        show_usage
        exit 1
        ;;

esac

# Validate timeout
if [ "$TIMEOUT" -lt 1 ] || [ "$TIMEOUT" -gt 900 ]; then
    print_error "Timeout must be between 1 and 900 seconds"
    exit 1
fi

print_status "Starting module deployment for: $MODULE_NAME"
print_status "Runtime: $RUNTIME_ENVIRONMENT"
print_status "Memory: ${MEMORY_SIZE}MB"
print_status "Timeout: ${TIMEOUT}s"
print_status "Environment: $ENVIRONMENT"
print_status "Using AWS profile: $AWS_PROFILE"
print_status "Using AWS region: $AWS_REGION"

# Check if source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    print_error "Source directory '$SOURCE_DIR' does not exist"
    exit 1
fi

# Compute absolute path for CodeUri to avoid relative path confusion
SOURCE_DIR_ABS=$(cd "$SOURCE_DIR" && pwd)

# Check if SAM template exists
if [ ! -f "$TEMPLATE_FILE" ]; then
    print_error "SAM template '$TEMPLATE_FILE' does not exist"
    exit 1
fi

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

# Shared data bucket name (derived convention)
SHARED_BUCKET="drbretto-ai-${ENVIRONMENT}-datalake"
print_status "Using shared data bucket: $SHARED_BUCKET"

# Build the SAM application
print_status "Building SAM application..."
sam build \
    --template-file "$TEMPLATE_FILE" \
    --use-container \
    --parameter-overrides \
        ModuleName="$MODULE_NAME" \
        RuntimeEnvironment="$RUNTIME_ENVIRONMENT" \
        MemorySize="$MEMORY_SIZE" \
        Timeout="$TIMEOUT" \
        Environment="$ENVIRONMENT" \
        SharedDataBucketName="$SHARED_BUCKET" \
        ModuleCodeUri="$SOURCE_DIR_ABS" \
        ModuleHandler="$HANDLER" \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION"

if [ $? -ne 0 ]; then
    print_error "SAM build failed"
    exit 1
fi

# Deploy the SAM application
print_status "Deploying module with SAM..."
BUILT_TEMPLATE=".aws-sam/build/template.yaml"
sam deploy \
    --template-file "$BUILT_TEMPLATE" \
    --stack-name "$STACK_NAME" \
    --parameter-overrides \
        ModuleName="$MODULE_NAME" \
        RuntimeEnvironment="$RUNTIME_ENVIRONMENT" \
        MemorySize="$MEMORY_SIZE" \
        Timeout="$TIMEOUT" \
        Environment="$ENVIRONMENT" \
        SharedDataBucketName="$SHARED_BUCKET" \
        ModuleCodeUri="$SOURCE_DIR_ABS" \
        ModuleHandler="$HANDLER" \
    --capabilities CAPABILITY_IAM \
    --no-confirm-changeset \
    --resolve-s3 \
    --s3-prefix "sam-artifacts/${MODULE_NAME}" \
    --no-fail-on-empty-changeset \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION"

if [ $? -ne 0 ]; then
    print_error "SAM deployment failed"
    exit 1
fi

# Get deployment outputs
print_status "Getting deployment outputs..."
API_ENDPOINT=$(aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --query 'Stacks[0].Outputs[?OutputKey==`ApiEndpoint`].OutputValue' \
    --output text \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION")

FUNCTION_ARN=$(aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --query 'Stacks[0].Outputs[?OutputKey==`FunctionArn`].OutputValue' \
    --output text \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION")

print_status "Deployment completed successfully!"
echo ""
echo "=== Deployment Summary ==="
echo "Module Name: $MODULE_NAME"
echo "Stack Name: $STACK_NAME"
echo "Environment: $ENVIRONMENT"
echo "Runtime: $RUNTIME_ENVIRONMENT"
echo "Memory: ${MEMORY_SIZE}MB"
echo "Timeout: ${TIMEOUT}s"
echo "Handler: $HANDLER"
echo "Function ARN: $FUNCTION_ARN"
echo "API Endpoint: $API_ENDPOINT"
echo "Shared Data Bucket: $SHARED_BUCKET"
echo ""
print_status "Your module is now deployed and accessible via the API endpoint above"
print_status "You can test the function using: sam local invoke --profile $AWS_PROFILE"