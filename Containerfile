FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/data
ENV PATH="/opt/venv/bin:${PATH}"

COPY vendor/shodan-python /tmp/shodan-python

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        python3 \
        python3-pip \
        python3-venv \
    && python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/venv/bin/pip install --no-cache-dir /tmp/shodan-python \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/shodan-python

WORKDIR /workspace

RUN mkdir -p /data /workspace

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh

USER 1000:1000

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["shodan"]
