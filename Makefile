.PHONY: setup run stop console test spec features lint lint-fix generate_data db-reset sh

setup:
	docker-compose build
	docker-compose run --rm web bin/rails db:create db:migrate

run:
	docker-compose up

stop:
	docker-compose down

console:
	docker-compose exec web bin/rails console

test:
	docker-compose exec web bundle exec rspec
	docker-compose exec web bundle exec cucumber

spec:
	docker-compose exec web bundle exec rspec

features:
	docker-compose exec web bundle exec cucumber

lint:
	docker-compose exec web bundle exec rubocop

lint-fix:
	docker-compose exec web bundle exec rubocop -A

generate_data:
	docker-compose exec web bin/rails generate_data

db-reset:
	docker-compose exec web bin/rails db:drop db:create db:migrate

sh:
	docker-compose exec web bash
