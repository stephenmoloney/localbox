FROM shellspec/shellspec-debian:0.28.1 AS upstream

FROM ubuntu:26.04

COPY --from=upstream /opt/shellspec /shellspec_src

ENV \
    DEBIAN_FRONTEND=noninteractive \
    SHELLSPEC_VERSION=0.28.1 \
    PATH="${PATH}:/home/ubuntu/.local/bin"
    # PATH="${PATH}:/home/ubuntu/.local/lib/shellspec"

RUN \
    apt-get update -y -qq && \
    apt-get install -y sudo curl git && \
    mkdir -p /home/ubuntu && \
    (getent group ubuntu >/dev/null || groupadd -r ubuntu) && \
    (id -u ubuntu >/dev/null 2>&1 || adduser \
        --ingroup ubuntu \
        --disabled-password \
        --shell /bin/bash \
        --gecos "ubuntu" \
        --home /home/ubuntu \
    ubuntu) && \
    usermod -a -G sudo ubuntu && \
    echo "%sudo ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers && \
    chown -R ubuntu:ubuntu /home/ubuntu

USER ubuntu

RUN \
    curl -fsSL https://git.io/shellspec | \
      sh -s -e "${SHELLSPEC_VERSION}" --yes && \
    sudo apt autoremove --purge -y curl git

WORKDIR /localbox
