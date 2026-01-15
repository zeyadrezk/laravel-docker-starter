# Laravel Docker Makefile
# Usage: make <command>

.PHONY: help setup up down restart build logs shell mysql redis artisan composer test fresh

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

setup: ## First time setup (build, install, migrate)
	docker-compose up -d --build
	@echo "Waiting for MySQL..."
	sleep 10
	docker-compose exec app composer install
	docker-compose exec app php artisan key:generate --force
	docker-compose exec app php artisan migrate --force
	@echo "Done! Visit http://localhost:8080"

up: ## Start containers
	docker-compose up -d

down: ## Stop containers
	docker-compose down

restart: ## Restart containers
	docker-compose restart

build: ## Rebuild containers
	docker-compose up -d --build

logs: ## View container logs
	docker-compose logs -f

shell: ## Enter PHP container shell
	docker-compose exec app bash

mysql: ## Enter MySQL shell
	docker-compose exec mysql mysql -u laravel -psecret laravel

redis: ## Enter Redis CLI
	docker-compose exec redis redis-cli

artisan: ## Run artisan command (usage: make artisan cmd="migrate")
	docker-compose exec app php artisan $(cmd)

composer: ## Run composer command (usage: make composer cmd="require package")
	docker-compose exec app composer $(cmd)

test: ## Run tests
	docker-compose exec app php artisan test

fresh: ## Fresh migration with seed
	docker-compose exec app php artisan migrate:fresh --seed

install: ## Install dependencies
	docker-compose exec app composer install

migrate: ## Run migrations
	docker-compose exec app php artisan migrate

seed: ## Run seeders
	docker-compose exec app php artisan db:seed

clear: ## Clear all cache
	docker-compose exec app php artisan config:clear
	docker-compose exec app php artisan cache:clear
	docker-compose exec app php artisan view:clear
	docker-compose exec app php artisan route:clear

ps: ## List running containers
	docker-compose ps
