FROM ghcr.io/actions/actions-runner:latest
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        curl \
        jq \
        gettext \
        unzip \
        ca-certificates \
        gnupg \
        software-properties-common \
        python3 \
        python3-pip \
        python3-venv && \
    \
     # Symlink python and pip if missing
    [ -e /usr/bin/python ] || ln -s /usr/bin/python3 /usr/bin/python && \
    [ -e /usr/bin/pip ] || ln -s /usr/bin/pip3 /usr/bin/pip && \
     \
    curl -L https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -o /usr/local/bin/yq && \
    chmod +x /usr/local/bin/yq && \
    \
    # Install AWS CLI v2
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws && \
    \
    curl -LO "https://dl.k8s.io/release/$(curl -Ls https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" && \
    install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl && \
    rm kubectl && \
    \
    # Clean up
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

    RUN usermod -aG docker runner

    USER runner
