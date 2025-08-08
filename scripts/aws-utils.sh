#!/bin/bash

# AWS Utilities Script for drbretto.ai
# Common AWS operations and helper functions

set -e

# Default values
AWS_PROFILE="default"
AWS_REGION="us-east-1"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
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
    echo -e "${BLUE}[AWS-UTILS]${NC} $1"
}

print_command() {
    echo -e "${CYAN}[CMD]${NC} $1"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  list-stacks           List all CloudFormation stacks"
    echo "  list-buckets          List all S3 buckets"
    echo "  list-functions        List all Lambda functions"
    echo "  describe-stack        Describe a specific CloudFormation stack"
    echo "  stack-outputs         Get outputs from a CloudFormation stack"
    echo "  stack-resources       List resources in a CloudFormation stack"
    echo "  delete-stack          Delete a CloudFormation stack"
    echo "  sync-s3               Sync local directory to S3 bucket"
    echo "  empty-bucket          Empty an S3 bucket"
    echo "  delete-bucket         Delete an S3 bucket (must be empty)"
    echo "  invoke-function       Invoke a Lambda function"
    echo "  function-logs         Get recent logs for a Lambda function"
    echo "  validate-credentials  Validate AWS credentials"
    echo "  whoami                Show current AWS identity"
    echo ""
    echo "Global Options:"
    echo "  --profile             AWS profile to use (default: default)"
    echo "  --region              AWS region (default: us-east-1)"
    echo "  -h, --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 list-stacks"
    echo "  $0 describe-stack --stack-name drbretto-ai-frontend"
    echo "  $0 sync-s3 --source ./dist --bucket my-bucket"
    echo "  $0 invoke-function --function-name my-function --payload '{\"test\":\"data\"}'"
}

# Parse global options
parse_global_options() {
    while [[ $# -gt 0 ]]; do
        case $1 in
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
                # Return remaining arguments
                echo "$@"
                return
                ;;
        esac
    done
}

# Validate AWS credentials
validate_credentials() {
    if ! aws sts get-caller-identity --profile "$AWS_PROFILE" --region "$AWS_REGION" &> /dev/null; then
        print_error "Invalid AWS credentials for profile: $AWS_PROFILE"
        exit 1
    fi
}

# Command: List CloudFormation stacks
cmd_list_stacks() {
    print_header "Listing CloudFormation stacks"
    validate_credentials
    
    aws cloudformation list-stacks \
        --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
        --query 'StackSummaries[*].[StackName,StackStatus,CreationTime]' \
        --output table \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
}

# Command: List S3 buckets
cmd_list_buckets() {
    print_header "Listing S3 buckets"
    validate_credentials
    
    aws s3 ls --profile "$AWS_PROFILE"
}

# Command: List Lambda functions
cmd_list_functions() {
    print_header "Listing Lambda functions"
    validate_credentials
    
    aws lambda list-functions \
        --query 'Functions[*].[FunctionName,Runtime,LastModified]' \
        --output table \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
}

# Command: Describe CloudFormation stack
cmd_describe_stack() {
    local stack_name=""
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --stack-name)
                stack_name="$2"
                shift 2
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$stack_name" ]; then
        print_error "Stack name is required"
        echo "Usage: $0 describe-stack --stack-name STACK_NAME"
        exit 1
    fi
    
    print_header "Describing stack: $stack_name"
    validate_credentials
    
    aws cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
}

# Command: Get stack outputs
cmd_stack_outputs() {
    local stack_name=""
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --stack-name)
                stack_name="$2"
                shift 2
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$stack_name" ]; then
        print_error "Stack name is required"
        echo "Usage: $0 stack-outputs --stack-name STACK_NAME"
        exit 1
    fi
    
    print_header "Getting outputs for stack: $stack_name"
    validate_credentials
    
    aws cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --query 'Stacks[0].Outputs' \
        --output table \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
}

# Command: List stack resources
cmd_stack_resources() {
    local stack_name=""
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --stack-name)
                stack_name="$2"
                shift 2
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$stack_name" ]; then
        print_error "Stack name is required"
        echo "Usage: $0 stack-resources --stack-name STACK_NAME"
        exit 1
    fi
    
    print_header "Listing resources for stack: $stack_name"
    validate_credentials
    
    aws cloudformation list-stack-resources \
        --stack-name "$stack_name" \
        --query 'StackResourceSummaries[*].[LogicalResourceId,ResourceType,ResourceStatus]' \
        --output table \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
}

# Command: Delete CloudFormation stack
cmd_delete_stack() {
    local stack_name=""
    local confirm=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --stack-name)
                stack_name="$2"
                shift 2
                ;;
            --confirm)
                confirm=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$stack_name" ]; then
        print_error "Stack name is required"
        echo "Usage: $0 delete-stack --stack-name STACK_NAME [--confirm]"
        exit 1
    fi
    
    if [ "$confirm" = false ]; then
        print_warning "This will delete the stack: $stack_name"
        read -p "Are you sure? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Stack deletion cancelled"
            exit 0
        fi
    fi
    
    print_header "Deleting stack: $stack_name"
    validate_credentials
    
    aws cloudformation delete-stack \
        --stack-name "$stack_name" \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
    
    print_status "Stack deletion initiated. Use 'list-stacks' to monitor progress."
}

# Command: Sync to S3
cmd_sync_s3() {
    local source=""
    local bucket=""
    local delete_flag=""
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --source)
                source="$2"
                shift 2
                ;;
            --bucket)
                bucket="$2"
                shift 2
                ;;
            --delete)
                delete_flag="--delete"
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$source" ] || [ -z "$bucket" ]; then
        print_error "Source directory and bucket name are required"
        echo "Usage: $0 sync-s3 --source SOURCE_DIR --bucket BUCKET_NAME [--delete]"
        exit 1
    fi
    
    if [ ! -d "$source" ]; then
        print_error "Source directory '$source' does not exist"
        exit 1
    fi
    
    print_header "Syncing $source to s3://$bucket"
    validate_credentials
    
    aws s3 sync "$source" "s3://$bucket" \
        $delete_flag \
        --profile "$AWS_PROFILE"
}

# Command: Empty S3 bucket
cmd_empty_bucket() {
    local bucket=""
    local confirm=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --bucket)
                bucket="$2"
                shift 2
                ;;
            --confirm)
                confirm=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$bucket" ]; then
        print_error "Bucket name is required"
        echo "Usage: $0 empty-bucket --bucket BUCKET_NAME [--confirm]"
        exit 1
    fi
    
    if [ "$confirm" = false ]; then
        print_warning "This will delete all objects in bucket: $bucket"
        read -p "Are you sure? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Bucket emptying cancelled"
            exit 0
        fi
    fi
    
    print_header "Emptying bucket: $bucket"
    validate_credentials
    
    aws s3 rm "s3://$bucket" --recursive --profile "$AWS_PROFILE"
}

# Command: Delete S3 bucket
cmd_delete_bucket() {
    local bucket=""
    local confirm=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --bucket)
                bucket="$2"
                shift 2
                ;;
            --confirm)
                confirm=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$bucket" ]; then
        print_error "Bucket name is required"
        echo "Usage: $0 delete-bucket --bucket BUCKET_NAME [--confirm]"
        exit 1
    fi
    
    if [ "$confirm" = false ]; then
        print_warning "This will delete the bucket: $bucket (must be empty)"
        read -p "Are you sure? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Bucket deletion cancelled"
            exit 0
        fi
    fi
    
    print_header "Deleting bucket: $bucket"
    validate_credentials
    
    aws s3 rb "s3://$bucket" --profile "$AWS_PROFILE"
}

# Command: Invoke Lambda function
cmd_invoke_function() {
    local function_name=""
    local payload="{}"
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --function-name)
                function_name="$2"
                shift 2
                ;;
            --payload)
                payload="$2"
                shift 2
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$function_name" ]; then
        print_error "Function name is required"
        echo "Usage: $0 invoke-function --function-name FUNCTION_NAME [--payload JSON_PAYLOAD]"
        exit 1
    fi
    
    print_header "Invoking function: $function_name"
    print_status "Payload: $payload"
    validate_credentials
    
    aws lambda invoke \
        --function-name "$function_name" \
        --payload "$payload" \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION" \
        response.json
    
    print_status "Response saved to response.json"
    cat response.json
    echo
}

# Command: Get function logs
cmd_function_logs() {
    local function_name=""
    local lines="50"
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --function-name)
                function_name="$2"
                shift 2
                ;;
            --lines)
                lines="$2"
                shift 2
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if [ -z "$function_name" ]; then
        print_error "Function name is required"
        echo "Usage: $0 function-logs --function-name FUNCTION_NAME [--lines NUMBER]"
        exit 1
    fi
    
    print_header "Getting logs for function: $function_name (last $lines lines)"
    validate_credentials
    
    aws logs tail "/aws/lambda/$function_name" \
        --since 1h \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION" | tail -n "$lines"
}

# Command: Validate credentials
cmd_validate_credentials() {
    print_header "Validating AWS credentials"
    validate_credentials
    print_status "AWS credentials are valid"
}

# Command: Show current identity
cmd_whoami() {
    print_header "Current AWS identity"
    validate_credentials
    
    aws sts get-caller-identity \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION"
}

# Main script logic
if [ $# -eq 0 ]; then
    show_usage
    exit 1
fi

# Parse global options and get remaining arguments
remaining_args=$(parse_global_options "$@")
set -- $remaining_args

# Get command
command="$1"
shift

# Execute command
case $command in
    list-stacks)
        cmd_list_stacks "$@"
        ;;
    list-buckets)
        cmd_list_buckets "$@"
        ;;
    list-functions)
        cmd_list_functions "$@"
        ;;
    describe-stack)
        cmd_describe_stack "$@"
        ;;
    stack-outputs)
        cmd_stack_outputs "$@"
        ;;
    stack-resources)
        cmd_stack_resources "$@"
        ;;
    delete-stack)
        cmd_delete_stack "$@"
        ;;
    sync-s3)
        cmd_sync_s3 "$@"
        ;;
    empty-bucket)
        cmd_empty_bucket "$@"
        ;;
    delete-bucket)
        cmd_delete_bucket "$@"
        ;;
    invoke-function)
        cmd_invoke_function "$@"
        ;;
    function-logs)
        cmd_function_logs "$@"
        ;;
    validate-credentials)
        cmd_validate_credentials "$@"
        ;;
    whoami)
        cmd_whoami "$@"
        ;;
    *)
        print_error "Unknown command: $command"
        show_usage
        exit 1
        ;;
esac