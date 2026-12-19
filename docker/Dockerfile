# syntax=docker/dockerfile:1.7

FROM debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS builder

ARG TARGETARCH
ARG PLIP_VERSION=3.0.2
ARG PLIP_TAG=v3.0.2
ARG PLIP_COMMIT=b0fabc39f253bb308d978b5fc6039bbe13511901
ARG PLIP_SOURCE_URL=https://github.com/pharmai/plip/archive/refs/tags/v3.0.2.tar.gz
ARG PLIP_SOURCE_SHA256=fe7b0096d7aa225cb503c614c16247963c07f3b7b95abcc5257e2037ba058162
ARG OPENBABEL_VERSION=3.2.1
ARG OPENBABEL_TAG=openbabel-3-2-1
ARG OPENBABEL_COMMIT=0e94434fa75c9f61095023e3c12e0d5f2ac035ff
ARG OPENBABEL_SOURCE_URL=https://github.com/OpenBabel/openbabel/archive/refs/tags/openbabel-3-2-1.tar.gz
ARG OPENBABEL_SOURCE_SHA256=e140c25480fe1678d00b9a52462368fa4e7805fba67b12ee496784437f3e239e

ENV DEBIAN_FRONTEND=noninteractive

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Debian security updates can change package revisions. Compare build-packages.tsv
# and the build log before retrying against a restored Debian snapshot.
RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            build-essential \
            ca-certificates \
            cmake \
            curl \
            libboost-filesystem-dev \
            libboost-iostreams-dev \
            libboost-program-options-dev \
            libcairo2-dev \
            libcoordgen-dev \
            libeigen3-dev \
            libmaeparser-dev \
            libxml2-dev \
            pkg-config \
            python3-dev \
            python3-pip \
            python3-setuptools \
            python3-venv \
            python3-wheel \
            rapidjson-dev \
            swig \
            zlib1g-dev; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/plip-build

# Open Babel tag archives may be regenerated. On a hash mismatch stop and
# compare the pinned commit and retained source archive before rebuilding.
RUN set -eux; \
    curl --retry 8 --retry-delay 2 --retry-all-errors \
      --connect-timeout 20 --max-time 1800 -fsSL \
      "${OPENBABEL_SOURCE_URL}" -o openbabel.tar.gz; \
    echo "${OPENBABEL_SOURCE_SHA256}  openbabel.tar.gz" | sha256sum -c -; \
    mkdir openbabel-source; \
    tar --no-same-owner -xzf openbabel.tar.gz -C openbabel-source --strip-components=1; \
    grep -F "set(BABEL_PATCH_VER 1)" openbabel-source/CMakeLists.txt >/dev/null; \
    cmake -S openbabel-source -B openbabel-build \
      -DCMAKE_BUILD_TYPE=MinSizeRel \
      -DCMAKE_INSTALL_PREFIX=/opt/openbabel \
      -DCMAKE_INSTALL_RPATH=/opt/openbabel/lib \
      -DCMAKE_SKIP_INSTALL_RPATH=OFF \
      -DBUILD_DOCS=OFF \
      -DBUILD_EXAMPLES=OFF \
      -DBUILD_GUI=OFF \
      -DENABLE_OPENMP=ON \
      -DENABLE_TESTS=OFF \
      -DMINIMAL_BUILD=OFF \
      -DOPENBABEL_USE_SYSTEM_RAPIDJSON=ON \
      -DOPTIMIZE_NATIVE=OFF \
      -DPYTHON_BINDINGS=ON \
      -DPYTHON_INSTDIR=/opt/openbabel/lib/python3/dist-packages \
      -DPython_EXECUTABLE=/usr/bin/python3 \
      -DRUN_SWIG=ON \
      -DWITH_COORDGEN=ON \
      -DWITH_INCHI=ON \
      -DWITH_JSON=ON \
      -DWITH_MAEPARSER=ON \
      2>&1 | tee openbabel-cmake.log; \
    grep -F "Using included inchi library" openbabel-cmake.log >/dev/null; \
    grep -F "Python bindings will be compiled" openbabel-cmake.log >/dev/null; \
    cmake --build openbabel-build --parallel 4; \
    cmake --install openbabel-build --strip; \
    mkdir -p \
      /opt/openbabel/share/licenses/openbabel \
      /opt/openbabel/share/provenance/openbabel \
      /opt/openbabel/share/source/openbabel; \
    install -m 0644 openbabel-source/COPYING \
      /opt/openbabel/share/licenses/openbabel/COPYING; \
    install -m 0644 openbabel.tar.gz \
      "/opt/openbabel/share/source/openbabel/openbabel-${OPENBABEL_VERSION}.tar.gz"; \
    install -m 0644 openbabel-cmake.log \
      /opt/openbabel/share/provenance/openbabel/cmake.log; \
    rm -rf \
      /opt/openbabel/include \
      /opt/openbabel/lib/cmake \
      /opt/openbabel/lib/pkgconfig \
      /opt/openbabel/share/man; \
    find /opt/openbabel -type f \( -name '*.a' -o -name '*.la' -o -name '*.pyc' \) -delete; \
    find /opt/openbabel -type d -name '__pycache__' -prune -exec rm -rf '{}' +

# PLIP tag archives may be regenerated. On a hash mismatch stop and
# compare the pinned commit and retained source archive before rebuilding.
RUN set -eux; \
    curl --retry 8 --retry-delay 2 --retry-all-errors \
      --connect-timeout 20 --max-time 1800 -fsSL \
      "${PLIP_SOURCE_URL}" -o plip.tar.gz; \
    echo "${PLIP_SOURCE_SHA256}  plip.tar.gz" | sha256sum -c -; \
    mkdir plip-source; \
    tar --no-same-owner -xzf plip.tar.gz -C plip-source --strip-components=1; \
    grep -Fx "__version__ = '3.0.2'" plip-source/plip/basic/config.py >/dev/null; \
    grep -F 'license = "GPL-2.0-only"' plip-source/pyproject.toml >/dev/null; \
    python3 -c 'import sys, importlib.metadata as md; assert sys.version_info >= (3, 10); assert int(md.version("setuptools").split(".")[0]) >= 77'; \
    python3 -m venv --system-site-packages /opt/plip/venv; \
    /opt/plip/venv/bin/pip install --no-index \
      --no-cache-dir \
      --no-compile \
      --no-deps \
      --no-build-isolation \
      ./plip-source; \
    test "$(/opt/plip/venv/bin/python -c 'from plip.basic.config import __version__; print(__version__)')" = "${PLIP_VERSION}"; \
    mkdir -p \
      /opt/plip/share/doc/plip \
      /opt/plip/share/licenses/plip \
      /opt/plip/share/provenance/plip \
      /opt/plip/share/source/plip \
      /opt/plip/share/testdata; \
    install -m 0644 plip-source/README.md plip-source/DOCUMENTATION.md \
      plip-source/CHANGES.txt plip-source/pyproject.toml \
      /opt/plip/share/doc/plip/; \
    install -m 0644 plip-source/LICENSE.txt \
      /opt/plip/share/licenses/plip/GPL-2.0.txt; \
    install -m 0644 plip.tar.gz \
      "/opt/plip/share/source/plip/plip-${PLIP_VERSION}.tar.gz"; \
    install -m 0644 plip-source/plip/test/pdb/1vsn.pdb \
      /opt/plip/share/testdata/1vsn.pdb; \
    install -m 0644 plip-source/plip/test/pdb/1h2t.pdb \
      /opt/plip/share/testdata/1h2t.pdb; \
    dpkg-query -W -f='${Package}\t${Version}\n' | sort \
      > /opt/plip/share/provenance/plip/build-packages.tsv; \
    { \
      printf 'upstream_name=PLIP\n'; \
      printf 'upstream_version=%s\n' "${PLIP_VERSION}"; \
      printf 'upstream_tag=%s\n' "${PLIP_TAG}"; \
      printf 'upstream_commit=%s\n' "${PLIP_COMMIT}"; \
      printf 'source_url=%s\n' "${PLIP_SOURCE_URL}"; \
      printf 'source_sha256=%s\n' "${PLIP_SOURCE_SHA256}"; \
      printf 'build_arch=%s\n' "${TARGETARCH:-unknown}"; \
      printf 'python_runtime=Debian 13 system Python with an app-specific venv\n'; \
      printf 'included=CLI, Python API, XML/TXT/gzip/stdout reports, local and remote PDB input, protein-ligand and protein-protein analysis, PyMOL sessions and PNG rendering\n'; \
      printf 'network_boundary=only PDB-ID input downloads from RCSB; local files and stdin run offline\n'; \
      printf 'external_runtime=Open Babel 3.2.1 Python bindings, PyMOL, ImageMagick 7\n'; \
      printf 'downstream_patch=none\n'; \
    } > /opt/plip/share/provenance/plip/source.txt; \
    { \
      printf 'upstream_name=Open Babel\n'; \
      printf 'upstream_version=%s\n' "${OPENBABEL_VERSION}"; \
      printf 'upstream_tag=%s\n' "${OPENBABEL_TAG}"; \
      printf 'upstream_commit=%s\n' "${OPENBABEL_COMMIT}"; \
      printf 'source_url=%s\n' "${OPENBABEL_SOURCE_URL}"; \
      printf 'source_sha256=%s\n' "${OPENBABEL_SOURCE_SHA256}"; \
      printf 'build_type=source cmake MinSizeRel with full plugins and Python bindings\n'; \
      printf 'downstream_patch=none\n'; \
    } > /opt/openbabel/share/provenance/openbabel/source.txt; \
    rm -rf \
      /opt/plip/venv/lib/python*/site-packages/pip* \
      /opt/plip/venv/lib/python*/site-packages/setuptools* \
      /opt/plip/venv/lib/python*/site-packages/pkg_resources* \
      /opt/plip/venv/lib/python*/site-packages/_distutils_hack; \
    rm -f /opt/plip/venv/bin/pip /opt/plip/venv/bin/pip3 /opt/plip/venv/bin/pip3.*; \
    find /opt/plip/venv -type f -name '*.pyc' -delete; \
    find /opt/plip/venv -type d -name '__pycache__' -prune -exec rm -rf '{}' +; \
    chmod -R a+rX /opt/plip /opt/openbabel

FROM debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

ARG TARGETARCH
ARG PLIP_VERSION=3.0.2
ARG PLIP_TAG=v3.0.2
ARG PLIP_COMMIT=b0fabc39f253bb308d978b5fc6039bbe13511901
ARG PLIP_SOURCE_SHA256=fe7b0096d7aa225cb503c614c16247963c07f3b7b95abcc5257e2037ba058162
ARG OPENBABEL_VERSION=3.2.1
ARG OPENBABEL_SOURCE_SHA256=e140c25480fe1678d00b9a52462368fa4e7805fba67b12ee496784437f3e239e

LABEL org.opencontainers.image.title="PLIP" \
      org.opencontainers.image.description="TAFFISH runtime for the Protein-Ligand Interaction Profiler" \
      org.opencontainers.image.source="https://github.com/pharmai/plip" \
      org.opencontainers.image.licenses="GPL-2.0-only"

ENV DEBIAN_FRONTEND=noninteractive

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Runtime packages follow signed Debian 13 indexes. Check runtime-packages.tsv
# and reproduce the recorded versions from Debian snapshots if mirrors drift.
RUN --mount=type=cache,id=taf-plip-apt-lists-${TARGETARCH},target=/var/lib/apt/lists,sharing=locked \
    --mount=type=cache,id=taf-plip-apt-archives-${TARGETARCH},target=/var/cache/apt,sharing=locked \
    set -eux; \
    rm -f /etc/apt/apt.conf.d/docker-clean; \
    printf 'Binary::apt::APT::Keep-Downloaded-Packages "true";\n' \
      > /etc/apt/apt.conf.d/keep-cache; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            bash \
            ca-certificates \
            coreutils \
            findutils \
            grep \
            imagemagick \
            libc-bin \
            libboost-filesystem1.83.0 \
            libboost-iostreams1.83.0 \
            libboost-program-options1.83.0 \
            libcairo2 \
            libcoordgen3 \
            libgomp1 \
            libmaeparser1 \
            libpython3.13 \
            libstdc++6 \
            libxml2 \
            pymol \
            python3 \
            python3-lxml \
            python3-numpy \
            python3-pymol \
            zlib1g; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /usr/share/man/*

COPY --from=builder /opt/openbabel /opt/openbabel
COPY --from=builder /opt/plip /opt/plip
COPY docker/plip-smoke.sh /opt/plip/share/testdata/plip-smoke.sh

ENV PATH=/opt/plip/venv/bin:/opt/openbabel/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    LD_LIBRARY_PATH=/opt/openbabel/lib \
    BABEL_LIBDIR=/opt/openbabel/lib/openbabel/3.2.1 \
    BABEL_DATADIR=/opt/openbabel/share/openbabel/3.2.1 \
    PYTHONPATH=/opt/openbabel/lib/python3/dist-packages \
    PYTHONNOUSERSITE=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    QT_QPA_PLATFORM=offscreen \
    TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=plip \
    TAFFISH_VERSION=3.0.2 \
    TAFFISH_RELEASE=1

RUN set -eux; \
    chmod 0755 /opt/plip/share/testdata/plip-smoke.sh; \
    dpkg-query -W -f='${Package}\t${Version}\n' | sort \
      > /opt/plip/share/provenance/plip/runtime-packages.tsv; \
    /opt/plip/share/testdata/plip-smoke.sh buildtime; \
    : > /tmp/plip-ldd.txt; \
    while IFS= read -r -d '' executable; do \
      ldd "${executable}" >> /tmp/plip-ldd.txt 2>&1 || true; \
    done < <(find /opt/openbabel/bin -type f -perm /111 -print0); \
    while IFS= read -r -d '' library; do \
      ldd "${library}" >> /tmp/plip-ldd.txt 2>&1 || true; \
    done < <(find /opt/openbabel/lib -type f \( -name '*.so' -o -name '*.so.*' \) -print0); \
    if grep -F 'not found' /tmp/plip-ldd.txt; then exit 1; fi; \
    echo "${PLIP_SOURCE_SHA256}  /opt/plip/share/source/plip/plip-${PLIP_VERSION}.tar.gz" | sha256sum -c -; \
    echo "${OPENBABEL_SOURCE_SHA256}  /opt/openbabel/share/source/openbabel/openbabel-${OPENBABEL_VERSION}.tar.gz" | sha256sum -c -; \
    grep -Fx "upstream_tag=${PLIP_TAG}" /opt/plip/share/provenance/plip/source.txt >/dev/null; \
    grep -Fx "upstream_commit=${PLIP_COMMIT}" /opt/plip/share/provenance/plip/source.txt >/dev/null; \
    rm -rf /tmp/taf-plip-* /tmp/plip-ldd.txt /root/.cache

WORKDIR /data
