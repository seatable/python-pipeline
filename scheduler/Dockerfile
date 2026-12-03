ARG BASE_IMAGE="python:3.12-slim-trixie@sha256:5e2bdb1b0d542d5039cffb8181c65930093949194a65c365dfb1b0fe13a4fa5b"
FROM ${BASE_IMAGE} AS compile-image

# Installation of the pip packages
WORKDIR /opt/scheduler
COPY ["app/requirements.txt", "/opt/scheduler/requirements.txt"]
RUN pip3 install --no-cache-dir --upgrade pip setuptools && \
    pip3 install -r /opt/scheduler/requirements.txt --user

### Runtime Image
FROM ${BASE_IMAGE} AS runtime-image

# Installation of the apt packages
RUN apt-get update --fix-missing && \
    export DEBIAN_FRONTEND=noninteractive && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        tzdata \
        default-mysql-client \
        procps \
        logrotate \
        cron \
        nginx && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# copy compiled pip packages in runtime-image
COPY --from=compile-image /root/.local /root/.local
ENV PATH=/root/.local/bin:$PATH

# nginx configuration
COPY ["nginx/nginx.conf", "/etc/nginx/nginx.conf"]
COPY ["nginx/scheduler.conf", "/etc/nginx/conf.d/scheduler.conf"]
RUN rm -rf /etc/nginx/sites-enabled /etc/nginx/sites-available /etc/nginx/conf.d/default.conf

# copy scheduler app
WORKDIR /opt/scheduler
COPY ["app/", "/opt/scheduler/"]
COPY ["version", "/opt/scheduler/version"]
COPY ["logrotate/", "/opt/scheduler/logrotate/"]
RUN mkdir -p /opt/scheduler/logs
RUN mkdir -p /opt/seatable/logs

# Upgrade pip and setuptools to fix vulnerabilities
RUN pip3 install --no-cache-dir --upgrade pip setuptools && \
    pip3 install -r /opt/scheduler/requirements.txt --user

# Add Tini
ENV TINI_VERSION=v0.19.0
ADD https://github.com/krallin/tini/releases/download/${TINI_VERSION}/tini /tini
RUN chmod +x /tini
ENTRYPOINT ["/tini", "--"]

# Run your program under Tini
CMD ["/opt/scheduler/entrypoint.sh"]
