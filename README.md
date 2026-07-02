# Deployment

This project uses Docker Compose for local and production deployments.

## Compose Files

| Environment | Compose File               |
| ----------- | -------------------------- |
| Development | `docker-compose-dev.yaml`  |
| Production  | `docker-compose-prod.yaml` |

## Prerequisites

* Docker
* Docker Compose (`docker compose` plugin or `docker-compose`)
* `.env.example` present in the repository

## First Run

The deployment script automatically creates a `.env` file from `.env.example` if it does not already exist.

```bash
chmod +x deploy.sh
```

## Usage

### Development

```bash
./deploy.sh --env dev
```

### Production

```bash
./deploy.sh --env prod
```

### Rebuild Images

```bash
./deploy.sh --env prod --build
```

### Pull Latest Images

```bash
./deploy.sh --env prod --pull
```

### Recreate `.env`

```bash
./deploy.sh --env prod --recreate-env
```

### View Logs

```bash
./deploy.sh --env prod --logs
```

### Stop Services

```bash
./deploy.sh --env prod --down
```

## Available Options

| Option           | Description                             |
| ---------------- | --------------------------------------- |
| `--env dev`      | Deploy using `docker-compose-dev.yaml`  |
| `--env prod`     | Deploy using `docker-compose-prod.yaml` |
| `--build`        | Rebuild images before starting          |
| `--pull`         | Pull latest images before starting      |
| `--recreate-env` | Recreate `.env` from `.env.example`     |
| `--logs`         | Follow container logs                   |
| `--down`         | Stop and remove containers              |
| `--help`         | Show usage information                  |

## Examples

```bash
# Start development environment
./deploy.sh --env dev

# Start production environment
./deploy.sh --env prod

# Deploy production with rebuild
./deploy.sh --env prod --build

# Pull latest images and start
./deploy.sh --env prod --pull

# Stop production services
./deploy.sh --env prod --down
```
