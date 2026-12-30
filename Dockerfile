FROM hexpm/elixir:1.19.5-erlang-28.0.4-ubuntu-noble-20260810 AS build

RUN apt-get update -y && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libncurses-dev \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV MIX_ENV=prod

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
COPY config config

RUN mix deps.get --only prod && mix deps.compile

COPY lib lib
COPY priv priv
COPY assets assets
COPY rel rel

RUN case "$(dpkg --print-architecture)" in \
    amd64) tailwind_target=linux-x64 ;; \
    arm64) tailwind_target=linux-arm64 ;; \
    *) echo "Unsupported build architecture: $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac \
    && curl --fail --location --silent --show-error \
        "https://github.com/tailwindlabs/tailwindcss/releases/download/v3.4.3/tailwindcss-${tailwind_target}" \
        --output "_build/tailwind-${tailwind_target}" \
    && chmod +x "_build/tailwind-${tailwind_target}"

RUN mix assets.deploy && mix release

FROM heroku/heroku:24 AS app

USER root

RUN apt-get update -y && apt-get install -y --no-install-recommends \
    libncurses6 \
    libssl3 \
    libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /app \
    && chown heroku:heroku /app

WORKDIR /app
USER heroku

COPY --from=build --chown=heroku:heroku /app/_build/prod/rel/philly_bands ./

CMD ["/app/bin/server"]