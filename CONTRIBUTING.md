# Contributing

## Branching

Use short-lived feature branches from `main`:

```text
feature/<description>
fix/<description>
docs/<description>
```

## Required checks

Backend changes should pass:

```bash
cd backend
bundle exec rails test
bundle exec rubocop . --config ../.rubocop.yml
```

Frontend changes should pass:

```bash
cd frontend
npm run lint
npm test
npm run build
```

Container-impacting changes should successfully build both Containerfiles.

## Satellite API changes

Collector changes must include a sanitized fixture and automated test demonstrating the source response shape that drove the change.
