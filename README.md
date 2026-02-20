# SRE_project

Rails application scaffolded with:

- Ruby `3.4.7`
- Rails `7.2.2.2`
- MySQL (`mysql2`)
- RSpec (`rspec-rails`)

## Setup

```bash
bundle install
bin/rails db:create
```

## Run with Docker Desktop

Start all services (Rails + MySQL):

```bash
docker compose up --build
```

Open the app at:

```text
http://localhost:3000
```

Open Jaeger UI at:

```text
http://localhost:16686
```

Open Grafana at:

```text
http://localhost:3001
```

Default local login:

```text
admin / admin
```

Verify traces:

```bash
# Trigger a request to the app
curl http://localhost:3000
```

Then in Jaeger UI, search for service:

```text
sre_project-web
```

In Grafana, go to `Explore`, select data source `Jaeger`, and search the same service name (`sre_project-web`).
An initial dashboard is auto-provisioned at `Dashboards` -> `SRE Project` -> `SRE Project Tracing`.

Useful commands:

```bash
# Run a one-off Rails command
docker compose run --rm web bundle exec rails db:migrate

# Run test suite in the container
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec

# Stop and remove containers
docker compose down

# Stop and remove containers + all persistent volumes (DB + Jaeger traces)
docker compose down -v
```

Jaeger trace data is stored in the Docker volume `jaeger_data`, so traces remain available after container restarts unless volumes are removed.

## Run tests

```bash
bundle exec rspec
```
