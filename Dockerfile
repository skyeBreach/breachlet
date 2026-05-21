# ==================================================================================================================== #
# Dockerfile - Application
#
# Multi-stage build for breachlet-server. Compile in a full Rust image, then copy the
# static binary into a minimal Debian runtime.
# ==================================================================================================================== #
# Builder

FROM rust:1.87-slim AS builder

WORKDIR /app

RUN apt-get update && apt-get install -y pkg-config libssl-dev && rm -rf /var/lib/apt/lists/*

COPY Cargo.toml Cargo.lock ./
COPY crates/app/Cargo.toml crates/app/
COPY crates/core/Cargo.toml crates/core/
COPY crates/domain/Cargo.toml crates/domain/
COPY crates/infra/Cargo.toml crates/infra/
COPY crates/interface/server/Cargo.toml crates/interface/server/
COPY crates/interface/frontend/Cargo.toml crates/interface/frontend/

COPY . .

RUN cargo build --release -p breachlet-server

# ==================================================================================================================== #
# Runtime

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y ca-certificates libssl3 && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/breachlet-server /usr/local/bin/breachlet-server

EXPOSE 3000

CMD ["breachlet-server"]