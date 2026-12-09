# Find eligible builder and runner images on Docker Hub.
# https://hub.docker.com/r/hexpm/elixir/tags
#
# Matches .tool-versions: elixir 1.18.4 / erlang 26.2.5
ARG ELIXIR_VERSION=1.18.4
ARG OTP_VERSION=26.2.5.21
ARG DEBIAN_VERSION=trixie-20260623-slim

ARG BUILDER_IMAGE="hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION}"
ARG RUNNER_IMAGE="debian:${DEBIAN_VERSION}"

FROM ${BUILDER_IMAGE} AS builder

# install build dependencies (Node needed for assets npm packages)
RUN apt-get update \
  && apt-get install -y --no-install-recommends build-essential git curl ca-certificates nodejs npm \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN mix local.hex --force \
  && mix local.rebar --force

ENV MIX_ENV="prod"

# install mix dependencies
COPY mix.exs mix.lock ./
RUN mix deps.get --only $MIX_ENV
RUN mkdir config

# copy compile-time config before compiling deps
COPY config/config.exs config/${MIX_ENV}.exs config/
RUN mix deps.compile

COPY priv priv
COPY lib lib
RUN mix compile

# assets: npm deps (fontawesome, flowbite, etc.) + esbuild/tailwind
COPY assets assets
RUN npm --prefix assets ci --omit=optional \
  && mix assets.setup \
  && mix assets.deploy

# runtime config is read at boot; release overlays include migrate/server scripts
COPY config/runtime.exs config/
COPY rel rel
RUN mix release

# ─── runtime image ─────────────────────────────────────────────
FROM ${RUNNER_IMAGE} AS final

RUN apt-get update \
  && apt-get install -y --no-install-recommends libstdc++6 openssl libncurses6 locales ca-certificates \
  && rm -rf /var/lib/apt/lists/*

RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen \
  && locale-gen

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

WORKDIR "/app"
RUN chown nobody /app

ENV MIX_ENV="prod"
ENV PHX_SERVER="true"

COPY --from=builder --chown=nobody:root /app/_build/${MIX_ENV}/rel/tekrem_ideas ./

USER nobody

EXPOSE 4000

# Migrates then starts the Phoenix server
CMD ["/app/bin/server"]
