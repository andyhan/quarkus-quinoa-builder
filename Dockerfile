ARG MAVEN_BASE_IMAGE=maven:3-eclipse-temurin-21

FROM ${MAVEN_BASE_IMAGE}

ARG NODE_VERSION=lts
ARG MVND_VERSION=1.0.6

ENV MVND_HOME=/opt/mvnd
ENV PATH="${MVND_HOME}/bin:${PATH}"
ENV MVND_BINARY_URL=https://downloads.apache.org/maven/mvnd/${MVND_VERSION}/maven-mvnd-${MVND_VERSION}-linux-amd64.tar.gz
ENV pnpm_config_registry="https://registry.npmmirror.com"

USER root

# Install NodeJS as root
# https://github.com/nodesource/distributions/blob/master/README.md#debinstall
RUN curl -sL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get update -qqy \
    && apt-get install -qqy gcc g++ make gettext nodejs \    
    && mkdir -p /opt/mvnd && curl -fL $MVND_BINARY_URL | tar zxv -C /opt/mvnd --strip-components=1 \ 
    && ln -s ${MVND_HOME}/bin/mvnd /usr/bin/mvnd \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/* 

    
# Copy standalone pnpm 12 (glibc build, includes node-gyp)
COPY --from=ghcr.io/pnpm/pnpm:12 /opt/pnpm /opt/pnpm
RUN for bin in pnpm pn pnpx pnx; do ln -s "/opt/pnpm/$bin" "/usr/local/bin/$bin"; done \
    && node -v \
    && pnpm -v