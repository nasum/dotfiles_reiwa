FROM ubuntu:26.04

ENV SHELL=/usr/bin/zsh

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    direnv \
    emacs-nox \
    gawk \
    git \
    language-pack-ja \
    peco \
    tmux \
    unzip \
    xz-utils \
    zsh \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root/dotfiles
COPY . .
RUN ./setup.sh

CMD ["zsh", "-l"]
