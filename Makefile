.PHONY: help up down restart logs bash composer artisan migrate seed test init build clean

# Default target
help:
	@echo "TCG Trading Stop - Laravel Docker Commands"
	@echo ""
	@echo "Setup:"
	@echo "  make init         Create fresh Laravel project (run once)"
	@echo "  make build        Build Docker images"
	@echo "  make up           Start all containers"
	@echo ""
	@echo "Control:"
	@echo "  make down         Stop all containers"
	@echo "  make restart      Restart all containers"
	@echo "  make logs         View container logs"
	@echo ""
	@echo "Development:"
	@echo "  make bash         Open bash in app container"
	@echo "  make composer     Run composer (e.g., make composer ARGS='require package')"
	@echo "  make artisan      Run artisan (e.g., make artisan ARGS='make:model Post')"
	@echo "  make migrate      Run database migrations"
	@echo "  make seed         Seed database"
	@echo "  make test         Run PHPUnit tests"
	@echo ""
	@echo "Node/Vite:"
	@echo "  make node         Start Node service for Vite HMR"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean        Remove all containers, volumes, and images"

# Initialize Laravel project (run once)
init:
	@echo "Building app container..."
	@docker compose build --build-arg USER_ID=$$(id -u) --build-arg GROUP_ID=$$(id -g) app
	@echo "Creating Laravel project..."
	@docker compose run --rm app sh -c "composer create-project laravel/laravel /tmp/laravel-temp && cp -r /tmp/laravel-temp/. /var/www/ && rm -rf /tmp/laravel-temp"
	@echo "Copying Docker-optimized .env..."
	@cp .env.example .env
	@echo "Starting containers..."
	@docker compose up -d
	@echo "Waiting for services to be healthy..."
	@sleep 15
	@echo "Generating application key..."
	@docker compose exec app php artisan key:generate
	@echo "Running migrations..."
	@docker compose exec app php artisan migrate
	@echo ""
	@echo "✅ Laravel app ready at http://localhost:8080"

# Build images
build:
	@docker compose build --build-arg USER_ID=$$(id -u) --build-arg GROUP_ID=$$(id -g)

# Start containers
up:
	@docker compose up -d
	@echo "✅ Services started. App: http://localhost:8080"

# Stop containers
down:
	@docker compose down

# Restart containers
restart:
	@docker compose restart

# View logs
logs:
	@docker compose logs -f

# Open bash in app container
bash:
	@docker compose exec app bash

# Run composer
composer:
	@docker compose exec app composer $(ARGS)

# Run artisan
artisan:
	@docker compose exec app php artisan $(ARGS)

# Run migrations
migrate:
	@docker compose exec app php artisan migrate

# Seed database
seed:
	@docker compose exec app php artisan db:seed

# Run tests
test:
	@docker compose exec app php artisan test

# Start node service
node:
	@docker compose --profile dev up -d node
	@echo "✅ Vite dev server: http://localhost:5173"

# Clean everything
clean:
	@echo "⚠️  This will remove all containers, volumes, and images!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker compose down -v --rmi all; \
		echo "✅ Cleaned up"; \
	fi
