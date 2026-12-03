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
#
# pdfmerge hard-pins pypdf==3.9.0 (vulnerable), which would conflict with the
# patched pypdf==7.2.0 in requirements.txt and make a single `pip install -r`
# fail with ResolutionImpossible. So install pdfmerge with --no-deps to bypass
# that pin; pypdf itself is pinned to the patched version in requirements.txt.
# attrbox (pdfmerge's CLI dependency) is installed separately with its own deps,
# because --no-deps would otherwise skip its docopt/tomli dependencies too.
RUN pip install --no-cache-dir --upgrade pip setuptools && \
    pip install --no-cache-dir --no-deps --user pdfmerge==1.0.0 && \
    pip install --no-cache-dir --user attrbox==0.1.5 && \
    pip install -r requirements.txt --no-cache-dir --user

## Runtime image
FROM ${BASE_IMAGE} AS runtime-image

RUN apt-get update && \
    apt-get upgrade -y && \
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
