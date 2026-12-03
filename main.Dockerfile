# The agent's container (Harbor's main) for Miroir tasks: the tools shell agents expect, and
# nothing of Miroir's. tmux and asciinema save terminus-2 an apt-get on every trial.
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      asciinema bash ca-certificates curl git jq procps python3 tmux \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /workspace
# Harbor's keepalive ignores SIGTERM, and Harbor copies the artifacts out before it stops main.
STOPSIGNAL SIGKILL
