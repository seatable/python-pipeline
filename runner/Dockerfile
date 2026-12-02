ARG BASE_IMAGE="python:3.12-slim-trixie@sha256:5e2bdb1b0d542d5039cffb8181c65930093949194a65c365dfb1b0fe13a4fa5b"

FROM ${BASE_IMAGE} AS compile-image

RUN apt-get update && \
    export DEBIAN_FRONTEND=noninteractive && \
    apt-get install -y --no-install-recommends \
        build-essential \
        libfreetype-dev \
        libfribidi-dev \
        libharfbuzz-dev \
        libjpeg62-turbo-dev \
        liblcms2-dev \
        libffi-dev \
        libimagequant-dev \
        libpng-dev \
        libwebp-dev \
        libxcb1-dev \
        libxslt1-dev \
        libopenjp2-7-dev \
        libssl-dev \
        libtiff-dev \
        tcl-dev \
        tk-dev \
        zlib1g-dev \
        python3-dev && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

VOLUME [ "/scripts" ]

WORKDIR /settings

COPY ./requirements.txt .

# Upgrade pip and setuptools to fix vulnerabilities
RUN pip install --no-cache-dir --upgrade pip setuptools && \
    pip install -r requirements.txt --no-cache-dir --user

## Runtime image
FROM ${BASE_IMAGE} AS runtime-image

RUN apt-get update && \
    apt-get install -y --no-install-recommends bash && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m -d /home/seatable -s /bin/sh seatable
USER seatable
WORKDIR /home/seatable

COPY --from=compile-image --chown=seatable /root/.local /home/seatable/.local
ENV PATH=/home/seatable/.local/bin:$PATH

COPY --chown=seatable ./entrypoint.sh .
RUN chmod +x entrypoint.sh

ENTRYPOINT ["/bin/sh", "./entrypoint.sh"]
