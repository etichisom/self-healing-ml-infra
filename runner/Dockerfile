FROM ubuntu:22.04

RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
    python3 \
    cron \
    logrotate \
    && rm -rf /var/lib/apt/lists/*

CMD ["bash", "-c", "cron && sleep infinity"]
