# Requirements Directory (`requirements/`)

This directory is for storing `requirements.txt` files for Python dependencies needed by Lambda functions or Lambda layers in this project.

## Usage

- Each `requirements.txt` file lists the Python packages needed for a specific Lambda function or Lambda layer.
- These files can be used by automation scripts to build Lambda layers (see project documentation for details).

## Using Requirements with Docker

- You can also use these `requirements.txt`, or other requirements files, to build Docker images for local development, testing, or custom Lambda runtimes and larger deployments.
- See the `docker/Dockerfile` in this project for an example:
  - The Dockerfile copies a `requirements.txt` file into the image and installs the dependencies with `pip`.
  - This approach is useful for local testing, packaging, or building custom Lambda environments.

> Adjust the Dockerfile and requirements as needed for your specific use case or Lambda function.