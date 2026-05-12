# Next.js VPS Production Setup

Production-ready Next.js deployment setup for Linux VPS using:

- PM2
- Nginx
- GitLab CI/CD
- SSL (Certbot)
- Bash Automation

---

# Version

```text
v1.0.0
```

---

# Author

```text
Faisal Alhaj
```

---

# Features

- Automated Next.js production setup
- Node.js installation using NVM
- PM2 process manager
- Nginx reverse proxy
- SSL certificate generation
- GitLab CI/CD deployment
- SSH deployment workflow
- Production-ready architecture

---

# Repository Structure

```text
nextjs-vps-production-setup/
│
├── nextjs-setup.sh
├── .gitlab-ci.yml
├── variables.example
├── README.md
│
└── .gitignore
```

---

# Stack

- Next.js
- Node.js
- PM2
- Nginx
- GitLab CI/CD
- Linux
- Ubuntu Server
- Bash

---

# Requirements

Before using this setup:

- Ubuntu VPS
- Domain pointed to VPS
- Deploy user already exists
- GitLab repository
- SSH access enabled

---

# Files

| File | Description |
|---|---|
| nextjs-setup.sh | Production server setup |
| .gitlab-ci.yml | GitLab CI/CD pipeline |
| variables.example | GitLab CI/CD variables |
| README.md | Documentation |

---

# 1. Clone Repository

```bash
git clone YOUR_REPOSITORY_URL
```

---

# 2. Enter Project

```bash
cd nextjs-vps-production-setup
```

---

# 3. Make Script Executable

```bash
chmod +x nextjs-setup.sh
```

---

# 4. Run Script

```bash
sudo ./nextjs-setup.sh
```

---

# What The Script Does

The script automatically:

- Installs Node.js
- Installs PM2
- Configures Nginx
- Generates SSL certificate
- Configures PM2 startup
- Configures GitLab SSH access
- Generates SSH deploy key
- Clones project repository
- Builds Next.js app
- Starts production server

---

# SSH Architecture

This setup uses two SSH connections.

---

## 1. VPS → GitLab

Used for:

- git clone
- git pull

The setup script automatically:

- Generates SSH key
- Configures known_hosts
- Displays public key

During setup you will see:

```text
ADD THIS SSH KEY TO GITLAB:
```

Copy the displayed public key.

Then add it inside GitLab repository:

```text
GitLab
→ Repository
→ Settings
→ Deploy Keys
```

Enable:

```text
Write access allowed
```

Then press:

```text
ENTER
```

to continue setup.

---

## 2. GitLab CI/CD → VPS

Used for:

- automated deployments
- remote deployment commands
- CI/CD pipelines

This requires adding:

```text
SSH_PRIVATE_KEY
```

inside:

```text
GitLab
→ Settings
→ CI/CD
→ Variables
```

---

# GitLab CI/CD Variables

Add these variables inside:

```text
GitLab
→ Settings
→ CI/CD
→ Variables
```

| Variable | Description |
|---|---|
| SSH_PRIVATE_KEY | Private SSH key for VPS access |
| VPS_IP | VPS public IP |
| VPS_USER | Linux deploy user |
| APP_PATH | Project path |
| APP_NAME | PM2 application name |
| APP_PORT | Application port |
| BRANCH | Deployment branch |

---

# Example Variables

```env
VPS_IP=1.1.1.1

VPS_USER=deploy

APP_PATH=/var/www/nextjs-app

APP_NAME=nextjs-app

APP_PORT=3000

BRANCH=main
```

---

# Deployment Flow

```text
git push
   ↓
GitLab Pipeline
   ↓
SSH To VPS
   ↓
git pull
   ↓
npm install
   ↓
npm run build
   ↓
pm2 restart
```

---

# PM2 Commands

## Show Apps

```bash
pm2 list
```

---

## Logs

```bash
pm2 logs
```

---

## Restart App

```bash
pm2 restart nextjs-app
```

---

## Stop App

```bash
pm2 stop nextjs-app
```

---

# Nginx Architecture

```text
Internet
   ↓
Nginx
   ↓
PM2
   ↓
Next.js
```

---

# SSL

SSL certificates are automatically generated using:

```text
Certbot
```

---

# Production Notes

Recommended for:

- Next.js SSR
- Next.js App Router
- Production VPS
- Small & Medium Projects

---

# Security

This setup supports:

- SSH deployment
- HTTPS
- Reverse proxy
- PM2 auto restart
- GitLab CI/CD

---

