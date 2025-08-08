# Use a Node.js base image that includes build tools
FROM node:20-slim

# Set the working directory
WORKDIR /app

# Install system dependencies for Python and general build tools
RUN apt-get update && \
    apt-get install -y \
    python3 \
    python3-pip \
    build-essential \
    git \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements/requirements.txt .
COPY requirements/requirements-dev.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN pip install --no-cache-dir -r requirements-dev.txt

# Copy Node.js package files
COPY package.json .
COPY package-lock.json .

# Install Node.js dependencies
RUN npm install

# Copy the application code into the container
COPY . /app/

# Set Python path to include src directory
ENV PYTHONPATH="/app/src"

# Expose a port if needed for development server (e.g., React dev server)
EXPOSE 3000

# Default command (can be overridden)
CMD ["bash"]
