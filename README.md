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

## Run tests

```bash
bundle exec rspec
```

## Build Docker image locally

```bash
docker build -t sre-project:local .
```

## GitHub Action: Create Image

You can create and push a Docker image to GHCR (`ghcr.io`) with either of these options:

1. In a PR comment, write: `create docker image`
2. In a PR comment, write: `/create docker image`
3. Run the `Create Image` workflow manually in the Actions tab (optional `image_tag` input)

Note: the PR comment command is enabled for PR branches from this repository (not forks).

Generated image format:

- `ghcr.io/<owner>/<repo>:pr-<PR_NUMBER>-<SHA7>` for PR comment command
- `ghcr.io/<owner>/<repo>:manual-<RUN_NUMBER>-<SHA7>` for manual workflow runs

The workflow also creates a downloadable artifact containing the Docker image as a tar file. You can:
- Download the artifact from the workflow run page in GitHub Actions
- Load it locally using: `docker load -i docker-image.tar`
- Artifacts are retained for 7 days
