# claude-docker

A minimal isolated workspace for Claude Code, running inside a Debian 13 Dev Container.
Claude can only touch files inside this workspace. Your host system is untouched.

## Prerequisites

- Windows 11 with WSL2 running Debian 13
- [VS Code](https://code.visualstudio.com/) with the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
- A Claude Pro account

---

## One-time setup

### 1. Install Docker in WSL2

```bash
bash ~/ws/claude-docker/setup-docker.sh
```

Then **log out and back in to WSL2** so your user picks up the `docker` group.

### 2. Open the workspace in VS Code

```bash
code ~/ws/claude-docker
```

### 3. Build and open the Dev Container

`Ctrl+Shift+P` → **Dev Containers: Rebuild and Reopen in Container**

The first build takes a few minutes while it pulls the Debian image and installs
Node and Claude Code. Subsequent opens are instant.

### 4. Log in to Claude

Open the VS Code integrated terminal (`` Ctrl+` ``). You are already inside the container. Run:

```bash
claude
```

Claude opens a browser window. Log in with your Pro account, and paste the code
back into the terminal when prompted. Done.

Your auth token is written to `~/.claude` inside the container, which is
bind-mounted to `~/.claude` on your host — so it persists across rebuilds
automatically. You will only need to log in again when the token expires.

---

## Daily use

Open the folder in VS Code and reopen in the container:

```bash
code ~/ws/claude-docker
```

If the container is not already running, VS Code will prompt you to reopen in
container. Then in the integrated terminal:

```bash
claude
```

Files you create or edit inside the container are immediately visible on your
host at `~/ws/claude-docker`. Ownership is seamless — no `chown` needed because
both host and container use UID 1000.

---

## Re-authentication

When your Pro token expires, Claude will prompt you to log in again. Just run
`claude` in the container terminal and follow the browser flow as before.
The token is saved back to the bind-mounted `~/.claude` automatically.

---

## Structure

```
~/ws/claude-docker/
├── .devcontainer/
│   ├── Dockerfile          # Debian 13, vscode user at UID 1000
│   └── devcontainer.json   # Node + Claude Code features, ~/.claude mount
├── setup-docker.sh         # One-time Docker install for WSL2
└── README.md
```

---

## Adding tools

Add packages to `.devcontainer/Dockerfile`, then rebuild:

`Ctrl+Shift+P` → **Dev Containers: Rebuild Container**

Example — add Python and ripgrep:

```dockerfile
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    ripgrep \
    && rm -rf /var/lib/apt/lists/*
```

Claude Code itself is managed via the Dev Container feature and auto-updates
inside the container — no Dockerfile changes needed for it.