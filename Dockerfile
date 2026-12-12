
# Inspired by:
# https://containers.dev/
# https://www.youtube.com/watch?v=owHfKAbJ6_M
# https://blog.saeloun.com/2022/07/12/docker-cache.html

ARG BASE_IMAGE=ruby:2.7.8-slim-bullseye
ARG CACHE_IMAGE=${BASE_IMAGE}

# Build stage for the gem cache
FROM ${CACHE_IMAGE} AS gem-cache

RUN mkdir -p /usr/local/bundle

# Image with Bundler and system dependencies installed
FROM ${BASE_IMAGE} AS base

# Debian Bullseye archive repositories
RUN printf '%s\n' \
    'deb https://archive.debian.org/debian bullseye main' \
    'deb https://archive.debian.org/debian bullseye-updates main' \
    'deb https://archive.debian.org/debian-security bullseye-security main' \
    > /etc/apt/sources.list \
    && rm -f /etc/apt/sources.list.d/*

# Install dependencies
RUN apt-get -o Acquire::Check-Valid-Until=false update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        gcc \
        cmake \
        git \
        jekyll \
        libstdc++6 \
        ca-certificates \
        bash \
        curl \
        tar \
    && rm -rf /var/lib/apt/lists/*

# Install Bundler
RUN gem install bundler:2.2.25

WORKDIR /usr/src/app

# Copy gems from a gem-cache build stage
FROM base AS gems

COPY --from=gem-cache /usr/local/bundle /usr/local/bundle

COPY Gemfile Gemfile.lock ./

RUN bundle install
