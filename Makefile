include .env
export

env-up:
	docker compose up -d todo_app_postgress

env-down:
	docker compose down