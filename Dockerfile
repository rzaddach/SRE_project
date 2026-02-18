# syntax = docker/dockerfile:1

# Development-focused Dockerfile for local Rails work.
# Build: docker build -t sre-project-dev .
# Run:   docker run --rm -it -p 3000:3000 -v "$PWD":/rails sre-project-dev

ARG RUBY_VERSION=3.4.7
FROM docker.io/library/ruby:$RUBY_VERSION-slim
ARG BUNDLER_VERSION=2.6.9

WORKDIR /rails

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      ca-certificates \
      default-libmysqlclient-dev \
      default-mysql-client \
      git \
      libyaml-dev \
      libvips \
      pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

ENV RAILS_ENV="development" \
    BUNDLE_DEPLOYMENT="0" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="test" \
    BUNDLE_FORCE_RUBY_PLATFORM="1" \
    BUNDLE_JOBS="4" \
    BUNDLE_RETRY="3"

RUN gem install bundler -v "$BUNDLER_VERSION"

COPY Gemfile Gemfile.lock ./
RUN bundle lock --add-platform x86_64-linux && bundle install

COPY . .

EXPOSE 3000
ENTRYPOINT ["./bin/docker-entrypoint"]
CMD ["./bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
