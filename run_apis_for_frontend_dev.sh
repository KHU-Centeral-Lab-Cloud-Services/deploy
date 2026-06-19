#!/bin/bash

# --- Configuration ---
ENV_FILE=".env"
ENV_EXAMPLE_FILE=".env.example"
COMPOSE_FILE="docker-compose.yaml"

# --- Functions ---

# Function to check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Function to display messages
message() {
  echo -e "\n\033[1;34m[INFO]\033[0m $1"
}

# Function to display success messages
success_message() {
  echo -e "\033[1;32m[SUCCESS]\033[0m $1"
}

# Function to display error messages
error_message() {
  echo -e "\033[1;31m[ERROR]\033[0m $1"
}

# Function to display warnings
warning_message() {
  echo -e "\033[1;33m[WARNING]\033[0m $1"
}

# --- Pre-checks ---
message "Checking prerequisites..."

if ! command_exists docker; then
  error_message "Docker is not installed. Please install Docker first."
  exit 1
fi

if ! command_exists docker-compose; then
  # Try to find docker compose if it's installed as 'docker compose' plugin
  if command_exists docker && docker compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE_CMD="docker compose"
    message "Using 'docker compose' plugin."
  else
    error_message "Docker Compose is not installed or not found in PATH. Please install Docker Compose."
    exit 1
  fi
else
  DOCKER_COMPOSE_CMD="docker-compose"
  message "Using 'docker-compose' command."
fi

if [ ! -f "$COMPOSE_FILE" ]; then
  error_message "docker-compose.yml not found in the current directory. Please ensure it's present."
  exit 1
fi

# --- Environment File Setup ---
if [ ! -f "$ENV_FILE" ]; then
  message "No .env file found. Creating one from $ENV_EXAMPLE_FILE..."
  if [ ! -f "$ENV_EXAMPLE_FILE" ]; then
    error_message "$ENV_EXAMPLE_FILE not found. Please create it manually or provide it."
    exit 1
  fi
  cp "$ENV_EXAMPLE_FILE" "$ENV_FILE"
  success_message ".env file created. Please review and update the passwords if necessary."
else
  message ".env file already exists. Skipping creation."
  # Optional: Prompt user to review if they want to update passwords
  read -p "Do you want to review/update the passwords in '$ENV_FILE'? (y/N): " review_env
  if [[ "$review_env" =~ ^[Yy]$ ]]; then
    if command_exists code; then
      code "$ENV_FILE"
    elif command_exists nano; then
      nano "$ENV_FILE"
    elif command_exists vim; then
      vim "$ENV_FILE"
    else
      warning_message "Could not auto-open '$ENV_FILE'. Please open it manually in your preferred editor."
    fi
  fi
fi

# --- Running Docker Compose ---
message "Starting Docker services using '$DOCKER_COMPOSE_CMD up -d'..."
if ! $DOCKER_COMPOSE_CMD up -d; then
  error_message "Failed to start Docker services. Check the output above for details."
  exit 1
fi

success_message "Docker services started successfully in detached mode."
message "You can now access:"
message "- Accounting API at: http://localhost:3002"
message "- CRM API at: http://localhost:8000"
message "\nTo stop the services, run: $DOCKER_COMPOSE_CMD down"
message "To view logs, run: $DOCKER_COMPOSE_CMD logs -f"

exit 0
