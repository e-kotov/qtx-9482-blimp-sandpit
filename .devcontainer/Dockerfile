FROM mcr.microsoft.com/devcontainers/base:debian

ARG QUARTO_VERSION=1.11.9

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        fontconfig \
        fonts-dejavu-core \
    && ARCH="$(dpkg --print-architecture)" \
    && curl -fsSL "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-${ARCH}.deb" \
        -o /tmp/quarto.deb \
    && dpkg -i /tmp/quarto.deb \
    && rm -f /tmp/quarto.deb \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
