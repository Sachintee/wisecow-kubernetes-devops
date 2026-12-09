
FROM ubuntu:22.04

LABEL maintainer="DevOps Project"
LABEL description="Wisecow Application"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    bash \
    fortune-mod \
    cowsay \
    netcat-openbsd \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

WORKDIR /app

COPY wisecow.sh /app/wisecow.sh

RUN chmod +x /app/wisecow.sh \
    && useradd -m -u 10001 wisecow \
    && chown -R wisecow:wisecow /app

USER 10001

EXPOSE 4499

CMD ["bash", "/app/wisecow.sh"]
