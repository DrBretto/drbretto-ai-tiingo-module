#!/bin/bash

# Frontend Deployment Script for drbretto.ai
# Deploys static frontend content to S3 and CloudFront using AWS SAM

set -e

# Default values
PROJECT_NAME="main-frontend"
BUILD_DIR="dist"
TEMPLATE_FILE="sam/templates/frontend.yaml"
STACK_NAME=""
AWS_PROFILE="default"
AWS_REGION="us-east-1"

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
    echo "  -p, --project-name    Project name (default: main-frontend)"
    echo "  -b, --build-dir       Build directory containing static files (default: dist)"
    echo "  -t, --template        SAM template file (default: sam/templates/frontend.yaml)"
    echo "  -s, --stack-name      CloudFormation stack name (default: drbretto-ai-{project-name}-frontend)"
    echo "  --profile             AWS profile to use (default: default)"
    echo "  --region              AWS region (default: us-east-1)"
    echo "  -h, --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --project-name my-app --build-dir build"
    echo "  $0 -p dashboard -b dist --profile personal"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--project-name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        -b|--build-dir)
            BUILD_DIR="$2"
            shift 2
            ;;
        -t|--template)
            TEMPLATE_FILE="$2"
            shift 2
            ;;
        -s|--stack-name)
            STACK_NAME="$2"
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

# Set default stack name if not provided
if [ -z "$STACK_NAME" ]; then
    STACK_NAME="drbretto-ai-${PROJECT_NAME}-frontend"
fi

print_status "Starting frontend deployment for project: $PROJECT_NAME"
print_status "Using AWS profile: $AWS_PROFILE"
print_status "Using AWS region: $AWS_REGION"

# Check if build directory exists
if [ ! -d "$BUILD_DIR" ]; then
    print_error "Build directory '$BUILD_DIR' does not exist"
    print_status "Please build your frontend first or specify the correct build directory"
    exit 1
fi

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

# Deploy infrastructure using SAM
print_status "Deploying infrastructure with SAM..."
sam deploy \
    --template-file "$TEMPLATE_FILE" \
    --stack-name "$STACK_NAME" \
    --parameter-overrides ProjectName="$PROJECT_NAME" \
    --capabilities CAPABILITY_IAM \
    --no-confirm-changeset \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION"

if [ $? -ne 0 ]; then
    print_error "SAM deployment failed"
    exit 1
fi

# Get the S3 bucket name from CloudFormation outputs
print_status "Getting S3 bucket name from stack outputs..."
BUCKET_NAME=$(aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
    --output text \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION")

if [ -z "$BUCKET_NAME" ]; then
    print_error "Could not retrieve bucket name from stack outputs"
    exit 1
fi

print_status "Bucket name: $BUCKET_NAME"

# Sync build files to S3
print_status "Syncing files to S3 bucket..."
aws s3 sync "$BUILD_DIR" "s3://$BUCKET_NAME" \
    --delete \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION"

if [ $? -ne 0 ]; then
    print_error "Failed to sync files to S3"
    exit 1
fi

# Get CloudFront distribution domain
print_status "Getting CloudFront distribution domain..."
CLOUDFRONT_DOMAIN=$(aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --query 'Stacks[0].Outputs[?OutputKey==`CloudFrontDomainName`].OutputValue' \
    --output text \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION")

# Get S3 website URL
WEBSITE_URL=$(aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --query 'Stacks[0].Outputs[?OutputKey==`BucketWebsiteURL`].OutputValue' \
    --output text \
    --profile "$AWS_PROFILE" \
    --region "$AWS_REGION")

print_status "Deployment completed successfully!"
echo ""
echo "=== Deployment Summary ==="
echo "Project Name: $PROJECT_NAME"
echo "Stack Name: $STACK_NAME"
echo "S3 Bucket: $BUCKET_NAME"
echo "S3 Website URL: $WEBSITE_URL"
if [ ! -z "$CLOUDFRONT_DOMAIN" ]; then
    echo "CloudFront URL: https://$CLOUDFRONT_DOMAIN"
fi
echo ""
print_status "Your frontend is now deployed and accessible via the URLs above"