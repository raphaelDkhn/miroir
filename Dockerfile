# syntax=docker/dockerfile:1
FROM rust:1.100.0-alpine3.22@sha256:f8ddfd4b265d9a9e7fd7c36821af4a55771aee2ac3894294687a66c709319be9 AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src ./src
# The cached target outlives this checkout, and COPY keeps the sources' mtimes, which cargo
# trusts: touching both crate roots rebuilds miroir's own code, while dependencies stay cached.
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/src/target \
    touch src/lib.rs src/main.rs \
 && cargo build --release --locked \
 && cp target/release/miroir /miroir

# The grader and the binary donor: world images copy /usr/local/bin/miroir, and every task names
# this image as its separate verifier, whose /tests/test.sh grades.
FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS miroir
RUN apk add --no-cache bash
COPY --from=build /miroir /usr/local/bin/miroir
COPY --chmod=0755 <<'EOF' /tests/test.sh
#!/bin/bash
exec miroir grade
EOF
WORKDIR /tests
# Harbor's keepalive ignores SIGTERM; nothing in this container needs a graceful stop.
STOPSIGNAL SIGKILL
