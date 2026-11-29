# Nexos Estudio Edit en modo headless, para que los agentes editen video en el servidor.
#
# Instala el .deb que genera el CI de este mismo repositorio. No compila nada,
# así que levanta en minutos y no necesita Rust ni 16 GB de RAM.
#
#   docker compose -f deploy/docker-compose.yml up -d --build
FROM debian:bookworm-slim

ARG VERSION=latest
ARG ARCH=x86_64
# Si VERSION=latest toma la última release; si no, el tag que le pases (v0.2.8).
ARG DEB_URL=""

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl jq \
      libgl1 libegl1 libx11-6 libxkbcommon0 libfontconfig1 libfreetype6 \
      libasound2 libssl3 libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    if [ -n "$DEB_URL" ]; then url="$DEB_URL"; \
    elif [ "$VERSION" = "latest" ]; then \
      url=$(curl -fsSL https://api.github.com/repos/siphoproyect/nexos-estudio-edit/releases/latest \
            | jq -r --arg a "$ARCH" '.assets[] | select(.name | test("linux-" + $a + ".*\\.deb$")) | .browser_download_url' \
            | head -1); \
    else \
      url="https://github.com/siphoproyect/nexos-estudio-edit/releases/download/${VERSION}/NexosEstudio-${VERSION#v}-linux-${ARCH}.deb"; \
    fi; \
    test -n "$url" || { echo "No encontré el .deb. Pasa --build-arg DEB_URL=..."; exit 1; }; \
    echo "Bajando $url"; \
    curl -fsSL "$url" -o /tmp/nexosestudio.deb; \
    apt-get update && apt-get install -y --no-install-recommends /tmp/nexosestudio.deb; \
    rm -f /tmp/nexosestudio.deb; \
    rm -rf /var/lib/apt/lists/*

# Usuario sin privilegios: el agente escribe solo en sus carpetas.
RUN useradd -m -u 10001 nexo
USER nexo
WORKDIR /home/nexo

# Dónde puede escribir el agente (proyectos y exportaciones).
ENV CONCAT_MCP_ROOTS=/trabajo
VOLUME ["/trabajo"]

# Sin ventana: el motor corre solo.
ENTRYPOINT ["nexosestudio", "--mcp", "headless"]
