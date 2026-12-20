FROM mcr.microsoft.com/devcontainers/base:debian

ARG QUARTO_VERSION=1.11.9
ARG Q2_VERSION=2.0.54
ARG PANDOC_VERSION=3.15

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
    && TYPST_BIN="$(find /opt/quarto -name typst -type f | head -n 1)" \
    && test -x "${TYPST_BIN}" && ln -sf "${TYPST_BIN}" /usr/local/bin/typst \
    && curl -fsSL "https://github.com/jgm/pandoc/releases/download/${PANDOC_VERSION}/pandoc-${PANDOC_VERSION}-linux-${ARCH}.tar.gz" \
        -o /tmp/pandoc.tar.gz \
    && tar -xzf /tmp/pandoc.tar.gz --strip-components=2 -C /usr/local/bin "pandoc-${PANDOC_VERSION}/bin/pandoc" \
    && chmod +x /usr/local/bin/pandoc \
    && rm -f /tmp/pandoc.tar.gz \
    && Q2_TAR="q2-${Q2_VERSION}-linux_${ARCH}.tar.gz" \
    && curl -fsSL "https://github.com/quarto-dev/q2/releases/download/v${Q2_VERSION}/${Q2_TAR}" \
        -o "/tmp/${Q2_TAR}" \
    && curl -fsSL "https://github.com/quarto-dev/q2/releases/download/v${Q2_VERSION}/${Q2_TAR}.sha256" \
        -o "/tmp/${Q2_TAR}.sha256" \
    && (cd /tmp && sha256sum -c "${Q2_TAR}.sha256") \
    && tar -xzf "/tmp/${Q2_TAR}" -C /usr/local/bin q2 \
    && chmod +x /usr/local/bin/q2 \
    && rm -f "/tmp/${Q2_TAR}" "/tmp/${Q2_TAR}.sha256" \
    && quarto --version \
    && q2 --version \
    && typst --version \
    && pandoc --version | head -n 1 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
