FROM debian:13
 
# Install dev essentials
RUN apt-get update && apt-get install -y \
    curl \
    git \
    bash \
    sudo \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*
 
# Create a non-root user with UID 1000 matching the host
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000
 
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m -s /bin/bash $USERNAME \
    && echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME
 
USER $USERNAME
