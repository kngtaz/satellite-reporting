.PHONY: up down build test lint backend-test frontend-test

up:
	podman compose up --build

down:
	podman compose down

build:
	podman compose build

test: backend-test frontend-test

backend-test:
	cd backend && bundle exec rails test

frontend-test:
	cd frontend && npm test

lint:
	cd backend && bundle exec rubocop . --config ../.rubocop.yml
	cd frontend && npm run lint
