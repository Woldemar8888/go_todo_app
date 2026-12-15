# ==============================================================================
# 1. ПЕРЕМЕННЫЕ И ОКРУЖЕНИЕ
# ==============================================================================

# Принудительно ставим UTF-8 для корректного отображения кириллицы в Windows
$(shell chcp 65001 >nul)

-include .env
export
export PROJECT_ROOT := $(CURDIR)

.PHONY: env-up env-down migrate-up migrate-down migrate-create migrate-action

# ==============================================================================
# 2. УПРАВЛЕНИЕ БАЗОЙ ДАННЫХ (DOCKER)
# ==============================================================================

env-up:
	@docker compose up -d todo_app_postgres

env-down:
	@docker compose down

# ==============================================================================
# 3. УПРАВЛЕНИЕ МИГРАЦИЯМИ
# ==============================================================================

migrate-up:
	@$(MAKE) migrate-action action="up"

migrate-down:
	@$(MAKE) migrate-action action="down"

# Создание новых файлов миграции. Пример: make migrate-create seq=init
migrate-create:
ifndef seq
	$(error Ошибка: Отсутствует параметр seq. Пример: make migrate-create seq=init)
endif
	@docker compose run --rm --remove-orphans migration-service \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

# Внутренняя цель для накатывания или отката миграций
migrate-action:
ifndef action
	$(error Ошибка: Не передан параметр action (up или down))
endif
	@docker compose run --rm --remove-orphans migration-service \
		-path /migrations \
		-database "postgres://$(POSTGRES_USER):$(POSTGRES_PASSWORD)@todo_app_postgres:5432/$(POSTGRES_DB)?sslmode=disable" \
		$(action)


# Временная команда для принудительного сброса и создания чистой БД
db-recreate:
	@docker exec -i env_postgres psql -U $(POSTGRES_USER) -d postgres -c "DROP DATABASE IF EXISTS $(POSTGRES_DB) WITH (FORCE);"
	@docker exec -i env_postgres psql -U $(POSTGRES_USER) -d postgres -c "CREATE DATABASE $(POSTGRES_DB);"

app-run:
	@go run cmd/app/main.go	


