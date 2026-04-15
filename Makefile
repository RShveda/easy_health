.PHONY: setup up down console test spec features lint lint-fix generate_data db-reset db-clean sh logs

setup:
	docker compose build
	docker compose run --rm web bin/rails db:create db:migrate
	docker compose run --rm -e DATABASE_URL=postgres://postgres:postgres@db:5432/easy_health_test web bin/rails db:create db:migrate

up:
	docker compose up -d

down:
	docker compose down

console:
	docker compose exec web bin/rails console

test:
	docker compose exec web bundle exec rspec
	docker compose exec web bundle exec cucumber

spec:
	docker compose exec web bundle exec rspec

features:
	docker compose exec web bundle exec cucumber

lint:
	docker compose exec web bundle exec rubocop

lint-fix:
	docker compose exec web bundle exec rubocop -A

generate_data:
	docker compose exec web bin/rails generate_data

db-reset:
	docker compose exec web bin/rails db:drop db:create db:migrate

db-clean:
	docker compose exec web bin/rails runner "ImportError.delete_all; Condition.delete_all; Medication.delete_all; Member.delete_all; UploadedFile.delete_all"

sh:
	docker compose exec web bash

logs:
	docker compose logs --tail=1000 -f
