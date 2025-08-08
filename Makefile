# Docker parameters
EXECUTABLE=drbretto-ai-template
DOCKER=docker
DOCKER_BUILD=$(DOCKER) build -f Dockerfile
COMMIT_HASH := $(shell git rev-parse --short HEAD 2>/dev/null || echo "no-git-hash")
TIMESTAMP ?= $(shell date +"%Y%m%d%H%M%S")
VERSION ?= $(shell git describe --tags --always 2>/dev/null || git rev-parse --short HEAD 2>/dev/null || echo "no-version")
CONTAINER_ID=drbretto-ai-template

.PHONY: all
all: docker-build

.PHONY: generate-timestamp
generate-timestamp:
	@echo $(TIMESTAMP) > /tmp/docker_timestamp

.PHONY: help
help: Makefile
	@echo
	@echo " Makefile commands"
	@echo
	@echo " Choose a make command to run"
	@echo
	@sed -n 's/^##//p' $< | column -t -s ':' | sed -e 's/^/ /'
	@echo

## docker-build: build docker image for the template environment
.PHONY: docker-build
docker-build: generate-timestamp
	$(DOCKER_BUILD) --platform=linux/amd64 \
		-t $(EXECUTABLE):latest .

## run: run the container locally
.PHONY: run
run:
	$(DOCKER) run -d --name $(CONTAINER_ID) -p 8081:8080 $(EXECUTABLE):latest

## clean-timestamp: clean the timestamp file
.PHONY: clean-timestamp
clean-timestamp:
	rm -f /tmp/docker_timestamp

## clean-logs: clean the logs directory
.PHONY: clean-logs
clean-logs:
	rm -rf logs/

## clean-test-site: clean the _TestSite directory
.PHONY: clean-test-site
clean-test-site:
	rm -rf _TestSite/

## clean-docker: clean the docker image
.PHONY: clean-docker
clean-docker:
	@if docker images -q $(EXECUTABLE):latest; then \
		echo "Removing Docker image $(EXECUTABLE):latest"; \
		docker rmi $(EXECUTABLE):latest; \
	else \
		echo "Docker image $(EXECUTABLE):latest does not exist"; \
	fi

## build-static: build static content (e.g., React frontend)
.PHONY: build-static
build-static:
	@echo "Building static content..."
	npm run build --prefix src/frontend || echo "No frontend build script found in src/frontend"

## deploy-s3-static: deploy static content to S3
.PHONY: deploy-s3-static
deploy-s3-static:
	@echo "Deploying static content to S3..."
	aws s3 sync build/ s3://$(S3_BUCKET_NAME) --delete

## sam-package: package AWS SAM application
.PHONY: sam-package
sam-package:
	@echo "Packaging SAM application..."
	sam package --template-file sam/template.yaml --output-template-file sam/packaged-template.yaml --s3-bucket $(SAM_S3_BUCKET)

## sam-deploy: deploy AWS SAM application
.PHONY: sam-deploy
sam-deploy: sam-package
	@echo "Deploying SAM application..."
	sam deploy --template-file sam/packaged-template.yaml --stack-name $(SAM_STACK_NAME) --capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM --region $(AWS_REGION)
