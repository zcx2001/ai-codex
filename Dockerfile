FROM ubuntu:24.04

ARG RUNNER=local

ENV DEBIAN_FRONTEND=noninteractive

# # 设置codex环境变量
# ENV PATH="/root/.local/bin:${PATH}"

# 修正中文显示
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

RUN if [ "${RUNNER}" != "github" ]; then \
        sed -i -E 's/(archive|security|ports).ubuntu.(org|com)/mirrors.aliyun.com/g' /etc/apt/sources.list.d/ubuntu.sources; \
    fi \ 
    && apt-get update && apt-get upgrade -y  \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        locales \ 
        tzdata \
        curl wget \
        unzip \
        jq \
        git python3 python3-pip python3-venv \
        ripgrep \
        dumb-init  \
    && locale-gen en_US.UTF-8  \
    && curl -fsSL https://chatgpt.com/codex/install.sh | \
        CODEX_HOME=/opt/codex \
        CODEX_INSTALL_DIR=/usr/local/bin \
        CODEX_NON_INTERACTIVE=true sh \
    && if [ "${RUNNER}" = "github" ]; then \
        sed -i -E 's/(archive|security|ports).ubuntu.(org|com)/mirrors.aliyun.com/g' /etc/apt/sources.list.d/ubuntu.sources; \
    fi \ 
    && rm -rf /var/lib/apt/lists/*

ENV CODEX_HOME=/root/.codex    

WORKDIR /work

ENTRYPOINT ["dumb-init", "--"]
CMD [ "bash" ]
