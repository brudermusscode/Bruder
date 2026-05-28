FROM ubuntu:26.04

LABEL MAINTAINER="brudermusscode <justin@heia.kim>"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update -q && \
    apt install -y \
    apt-transport-https \
    lsb-release \
    software-properties-common \
    gnupg2 \
    curl \
    ca-certificates \
    ubuntu-keyring \
    libzip-dev \
    libicu-dev \
    libcurl4-openssl-dev \
    git \
    zip \
    unzip \
    nodejs

# nginx. Why ondrej, why we need this instead of your ppa :(
RUN mkdir -p /etc/apt/keyrings && \
    curl -fsSL https://nginx.org/keys/nginx_signing.key \
    | gpg --dearmor -o /etc/apt/keyrings/nginx.gpg

RUN echo "deb [signed-by=/etc/apt/keyrings/nginx.gpg] \
    http://nginx.org/packages/ubuntu $(lsb_release -cs) nginx" \
    > /etc/apt/sources.list.d/nginx.list

# Install and configure nginx.
RUN apt install -y nginx
RUN rm -f /var/log/nginx/access.log /var/log/nginx/error.log && \
    ln -sf /dev/stdout /var/log/nginx/access.log && \
    ln -sf /dev/stderr /var/log/nginx/error.log

WORKDIR /data

COPY . .

# For dev purposes, I install composer manually through the
# command line to get the auto completion of required classes. In
# the deploy package, composer will be installed through the
# Dockerfile.

RUN chown www-data -R public storage

EXPOSE 80

ENTRYPOINT ["/data/docker/entrypoint.sh"]
