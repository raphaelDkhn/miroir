# The agent's container (Harbor's main) for Miroir tasks: the tools shell agents expect, and
# nothing of Miroir's. tmux and asciinema save terminus-2 an apt-get on every trial.
FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      asciinema bash ca-certificates curl git jq procps python3 tmux \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /workspace
# Harbor's keepalive ignores SIGTERM, and Harbor copies the artifacts out before it stops main.
STOPSIGNAL SIGKILL
