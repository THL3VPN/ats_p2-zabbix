# Zabbix Proxy Automated Installer

This repository contains an automated installation script for deploying a Zabbix Proxy using Docker and Docker Compose on Ubuntu Linux.

The script performs the following tasks automatically:

- Updates Linux packages
- Installs Docker
- Installs Docker Compose
- Installs required utilities
- Installs open ssh server and enables it
- Creates Zabbix working directory
- Generates `docker-compose.yml`
- Starts Zabbix Proxy container
- Verifies container status

---

# Requirements

- Ubuntu Linux
- User with `sudo` privileges
- Internet connectivity

---

# Quick Install

Run the following command:

```bash
curl -fsSL https://raw.githubusercontent.com/<your-username>/<your-repo>/main/install-v1.sh | bash