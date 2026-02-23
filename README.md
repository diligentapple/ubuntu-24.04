# Ubuntu VPS-like Docker Image

A minimal Ubuntu-based Docker image that behaves like a lightweight VPS for testing, development, and training.

It starts an SSH server by default and allows runtime user/password setup through environment variables.

## Features

- Based on `ubuntu:24.04`
- OpenSSH server enabled by default
- Runtime credentials via environment variables
- Simple and reproducible local VPS simulation

## Quick Start (using your GHCR image)

```bash
docker run -d \
  --name ubuntu \
  -p 2222:22 \
  -e SSH_USER=ubuntu \
  -e SSH_PASSWORD='ubuntu!23' \
  ghcr.io/diligentapple/ubuntu:24.04
```
or for other ubuntu versions:
```bash
ghcr.io/diligentapple/ubuntu:<version>
```
Then connect using:

```bash
ssh ubuntu@localhost -p 2222
```

## Step-by-step: deploy on a VPS provider

If your VPS provider asks for a Docker image, here is a practical end-to-end flow.

### 1) Create a Linux VPS

- Provision a VPS (Ubuntu 22.04/24.04 is fine).
- Ensure you can SSH into the host as root or a sudo user.

### 2) Install Docker on the VPS host

Run these commands on the VPS host:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo \"$VERSION_CODENAME\") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
```

### 3) Pull and run your GHCR image

On the VPS host:

```bash
docker pull ghcr.io/diligentapple/ubuntu:24.04

docker run -d \
  --name ubuntu \
  --restart unless-stopped \
  -p 2222:22 \
  -e SSH_USER=ubuntu \
  -e SSH_PASSWORD='ubuntu!23' \
  ghcr.io/diligentapple/ubuntu:24.04
```

### 4) Open firewall/security group for SSH port 2222

- In your cloud firewall/security group, allow inbound `TCP 2222`.
- If using host firewall (`ufw`), run:

```bash
sudo ufw allow 2222/tcp
sudo ufw reload
```

### 5) Connect from your laptop/workstation

```bash
ssh ubuntu@<YOUR_VPS_PUBLIC_IP> -p 2222
```

Example:

```bash
ssh ubuntu@203.0.113.10 -p 2222
```

### 6) Verify container is healthy

```bash
docker ps
docker logs --tail 50 ubuntu
```

## Building other Ubuntu versions

The Dockerfile accepts a build argument `UBUNTU_VERSION` (default `24.04`).
A GitHub Actions workflow automatically builds and pushes the image to GHCR on every push to `main`.

To build and push a different Ubuntu version, trigger the workflow manually from the **Actions** tab and enter the desired version (e.g. `22.04`, `20.04`).
After the workflow runs you can pull it with:

```bash
docker pull ghcr.io/diligentapple/ubuntu:22.04
```

### Build and publish manually

```bash
# Default (24.04)
docker build -t ghcr.io/diligentapple/ubuntu:24.04 .

# Other version
docker build --build-arg UBUNTU_VERSION=22.04 -t ghcr.io/diligentapple/ubuntu:22.04 .

echo <YOUR_GITHUB_TOKEN> | docker login ghcr.io -u diligentapple --password-stdin
docker push ghcr.io/diligentapple/ubuntu:22.04
```

## Useful operations

Stop/start:

```bash
docker stop ubuntu
docker start ubuntu
```

Change password (recreate container with new env vars):

```bash
docker rm -f ubuntu
docker run -d \
  --name ubuntu \
  --restart unless-stopped \
  -p 2222:22 \
  -e SSH_USER=ubuntu \
  -e SSH_PASSWORD='new-strong-password' \
  ghcr.io/diligentapple/ubuntu:24.04
```

## Environment Variables

- `SSH_USER` (default: `ubuntu`): user to create/update.
- `SSH_PASSWORD` (default: `ubuntu!23`): password set for `SSH_USER`.

## Build Locally

```bash
docker build -t ghcr.io/diligentapple/ubuntu:24.04 .

# Or a different version:
docker build --build-arg UBUNTU_VERSION=22.04 -t ghcr.io/diligentapple/ubuntu:22.04 .
```

## Security Notes

- This image is intentionally simple for lab/testing and internal usage.
- For internet-exposed usage, use key-based SSH auth and disable password authentication.
- Use strong credentials and limit source IP ranges in cloud firewall rules.
