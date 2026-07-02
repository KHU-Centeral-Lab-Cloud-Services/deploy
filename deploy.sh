#!/usr/bin/env bash

set -euo pipefail

ENV_FILE=".env"
ENV_EXAMPLE_FILE=".env.example"

ENVIRONMENT="dev"
RECREATE_ENV=false
BUILD=false
PULL=false
DOWN=false
LOGS=false

message() {
  echo -e "\n\033[1;34m[INFO]\033[0m $1"
}

success() {
  echo -e "\033[1;32m[SUCCESS]\033[0m $1"
}

warning() {
  echo -e "\033[1;33m[WARNING]\033[0m $1"
}

error() {
  echo -e "\033[1;31m[ERROR]\033[0m $1"
}

usage() {
cat << EOF
Usage:
  ./deploy.sh [options]

Options:
  --env dev|prod       Deployment environment (default: dev)
  --recreate-env       Recreate .env from .env.example
  --build              Build images before starting
  --pull               Pull latest images
  --down               Stop services
  --logs               Follow logs
  -h, --help           Show this help

Examples:

  ./deploy.sh --env dev

  ./deploy.sh --env prod --build

  ./deploy.sh --env prod --pull

  ./deploy.sh --env prod --down

  ./deploy.sh --env dev --logs

EOF
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --env)
      ENVIRONMENT="$2"
      shift 2
      ;;
    --recreate-env)
      RECREATE_ENV=true
      shift
      ;;
    --build)
      BUILD=true
      shift
      ;;
    --pull)
      PULL=true
      shift
      ;;
    --down)
      DOWN=true
      shift
      ;;
    --logs)
      LOGS=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      error "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

case "$ENVIRONMENT" in
  dev)
    COMPOSE_FILE="docker-compose-dev.yaml"
    ;;
  prod)
    COMPOSE_FILE="docker-compose-prod.yaml"
    ;;
  *)
    error "Invalid environment: $ENVIRONMENT"
    exit 1
    ;;
esac

message "Checking prerequisites..."

if ! command_exists docker; then
  error "Docker is not installed."
  exit 1
fi

if docker compose version >/dev/null 2>&1; then
  DOCKER_COMPOSE_CMD="docker compose"
elif command_exists docker-compose; then
  DOCKER_COMPOSE_CMD="docker-compose"
else
  error "Docker Compose not found."
  exit 1
fi

message "Using: $DOCKER_COMPOSE_CMD"
message "Compose file: $COMPOSE_FILE"

if [[ ! -f "$COMPOSE_FILE" ]]; then
  error "$COMPOSE_FILE not found."
  exit 1
fi

if [[ "$RECREATE_ENV" == "true" ]]; then
  rm -f "$ENV_FILE"
fi

if [[ ! -f "$ENV_FILE" ]]; then
  if [[ ! -f "$ENV_EXAMPLE_FILE" ]]; then
    error "$ENV_EXAMPLE_FILE not found."
    exit 1
  fi

  cp "$ENV_EXAMPLE_FILE" "$ENV_FILE"
  success "Created .env from .env.example"
fi

if [[ "$PULL" == "true" ]]; then
  message "Pulling images..."
  $DOCKER_COMPOSE_CMD -f "$COMPOSE_FILE" pull
fi

if [[ "$DOWN" == "true" ]]; then
  message "Stopping services..."
  $DOCKER_COMPOSE_CMD -f "$COMPOSE_FILE" down
  success "Services stopped."
  exit 0
fi

CMD="$DOCKER_COMPOSE_CMD -f $COMPOSE_FILE up -d"

if [[ "$BUILD" == "true" ]]; then
  CMD="$CMD --build"
fi

message "Starting services..."
eval "$CMD"

success "Services started successfully."

if [[ "$LOGS" == "true" ]]; then
  $DOCKER_COMPOSE_CMD -f "$COMPOSE_FILE" logs -f
fi
