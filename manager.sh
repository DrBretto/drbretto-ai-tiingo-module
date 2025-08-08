#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_message() {
    color=$1
    message=$2
    echo -e "${color}${message}${NC}"
}

# Main script
case "$1" in
"build-docker")
    print_message $GREEN "Building Docker image..."
    make docker-build
    ;;
"run-docker")
    print_message $GREEN "Running Docker container..."
    make run
    ;;
"build-static")
    print_message $GREEN "Building static content..."
    make build-static
    ;;
"deploy-s3")
    print_message $GREEN "Deploying static content to S3..."
    make deploy-s3-static
    ;;
"sam-package")
    print_message $GREEN "Packaging SAM application..."
    make sam-package
    ;;
"sam-deploy")
    print_message $GREEN "Deploying SAM application..."
    make sam-deploy
    ;;
"test")
    print_message $GREEN "Running tests..."
    npm test
    ;;
"clean")
    print_message $YELLOW "Cleaning up..."
    make clean-timestamp
    make clean-logs
    make clean-test-site
    make clean-docker
    ;;
*)
    echo "Usage: $0 {build-docker|run-docker|build-static|deploy-s3|sam-package|sam-deploy|test|clean}"
    echo "  build-docker   - Build the Docker image for the template environment"
    echo "  run-docker     - Run the Docker container locally"
    echo "  build-static   - Build static frontend content"
    echo "  deploy-s3      - Deploy static content to S3"
    echo "  sam-package    - Package AWS SAM application"
    echo "  sam-deploy     - Deploy AWS SAM application"
    echo "  test           - Run project tests"
    echo "  clean          - Clean up generated files and Docker images/containers"
    exit 1
    ;;
esac
