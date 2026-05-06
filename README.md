*This project has been created as part of the 42 curriculum by arasoloa.*

# Inception

<p align="center">
  <img src="https://imgs.search.brave.com/_d1Zt8qfUEyzZo7D-gxAD00jeKGb5eLQylZIg7vqfSA/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly93YWxs/cGFwZXJhY2Nlc3Mu/Y29tL2Z1bGwvMTI2/NDgxNy5qcGc" />
 </p>

## Description

Inception is a system administration project from the 42 curriculum that involves building a small but complete web infrastructure using **Docker** and **Docker Compose**. The goal is to set up a multi-service environment — including a web server, a CMS, and a database — all running in isolated containers orchestrated together, and deployed inside a virtual machine.

<p align="center">
  <img src="https://imgs.search.brave.com/Byu84orFI1U7Dx21zNK8NNu2yRp4xXGFgvjtiFYMojk/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pbWcu/ZnJlZXBpay5jb20v/cGhvdG9zLWdyYXR1/aXRlL2NvbnRlbmV1/cnMtZXhwZWRpdGlv/bi1jb2xvcmVzLWVt/cGlsZXMtaGF1dGV1/cl8yMy0yMTUxOTg5/NTQ3LmpwZz9zZW10/PWFpc19oeWJyaWQm/dz03NDAmcT04MA" />
 </p>

The stack consists of:
- **NGINX** — the only entry point, serving over TLS (port 443)
- **WordPress** — the CMS, running with php-fpm
- **MariaDB** — the relational database backend for WordPress

Each service runs in its own Docker container, built from a custom `Dockerfile` using either Alpine or Debian as the base image. No pre-built images from Docker Hub are used (except the base OS images).

### Docker in this project
<p align="center">
  <img src="https://user-images.githubusercontent.com/51337012/136520110-eef3e002-04c8-4b7f-b438-6a32d299c26f.png" />
 </p>
Docker is used as the core technology for containerization. Each service is defined as a separate container, orchestrated via `docker-compose.yml`. The project uses:

- **Custom Dockerfiles** for each service (NGINX, WordPress, MariaDB)
- **Named volumes** to persist WordPress files and the MariaDB database
- **A custom Docker network** (bridge mode) so containers communicate by service name without exposing ports to the host unnecessarily
- **Docker secrets** to manage sensitive credentials

The sources included in this project are:
- Base OS images: `debian:bookworm`
- No third-party or pre-built application images

### Design Choices


#### Virtual Machines vs Docker

<p align="center">
  <img src="https://imgs.search.brave.com/NJTfvOnGw5OujgaINh6xdVIrVLgU4tb6HejfBd_Io0Q/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly93d3cu/ZnJlZWNvZGVjYW1w/Lm9yZy9uZXdzL2Nv/bnRlbnQvaW1hZ2Vz/L3NpemUvdzIwMDAv/MjAyMi8wNy9kb2Nr/ZXItdnMtdm0tZGlm/Zi5wbmc" />
 </p>

| Virtual Machines | Docker |
|---|---|
| Full OS per VM, high resource usage | Shares host OS kernel, lightweight |
| Slower to start (minutes) | Fast startup (seconds) |
| Strong hardware-level isolation | Process-level isolation via namespaces/cgroups |
| Good for running different OS types | Best for packaging and running applications |
| Managed with tools like VirtualBox, VMware | Managed with Docker Engine / Compose |

In this project, Docker containers are preferred because the goal is to isolate **services**, not full operating systems. The VM is used as the host environment (as required by 42), while Docker handles service-level isolation.

#### Secrets vs Environment Variables

<p align="center">
  <img src="https://imgs.search.brave.com/Z5dBfochgcmPS4nkxZlGkS0HSalJrhn0491r8ft_-qE/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9jZG4u/YWN0aXZlc3RhdGUu/Y29tL3dwLWNvbnRl/bnQvdXBsb2Fkcy8y/MDE5LzEyL1Zhcmlh/YmxlVnNTZWNyZXRz/LTEwMjR4NTc2LnBu/Zw" />
 </p>

| Docker Secrets | Environment Variables |
|---|---|
| Stored as files, not exposed in `docker inspect` | Visible in `docker inspect` and process env |
| More secure for sensitive data (passwords, keys) | Convenient but leak-prone |
| Requires Swarm or manual secret mounting | Supported natively by Docker Compose |
| Recommended for production workloads | Acceptable for non-sensitive config |

In this project, **secrets** are used for database passwords and WordPress credentials to avoid exposing them in environment variables or the Compose file. They are mounted as files under `/run/secrets/` inside containers.

#### Docker Network vs Host Network

| Docker Network (bridge) | Host Network |
|---|---|
| Containers get their own IP namespace | Containers share the host's network stack |
| Inter-container communication by service name | No network isolation from host |
| Ports must be explicitly published | No port mapping needed |
| Better isolation and security | Better raw performance |

This project uses a **custom bridge network** so that NGINX, WordPress, and MariaDB can communicate using their service names (e.g., `wordpress:9000`, `mariadb:3306`) without exposing unnecessary ports to the outside world. Only port 443 (NGINX) is published to the host.

#### Docker Volumes vs Bind Mounts

<p align="center">
  <img src="https://imgs.search.brave.com/aINi9Y2v17BE_Go3r82ykiuv-FhNIr79ocw4PKytRLc/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pMC53/cC5jb20vd3d3Lm1h/Z2V0b3AuY29tL2Js/b2cvd3AtY29udGVu/dC91cGxvYWRzLzIw/MjUvMDUvVW5kZXJz/dGFuZGluZy1Eb2Nr/ZXItVm9sdW1lcy1h/bmQtQmluZC1Nb3Vu/dHMucG5nP3Jlc2l6/ZT04MDAsNDQ1JnNz/bD0x" />
 </p>

| Docker Volumes | Bind Mounts |
|---|---|
| Managed by Docker, stored in `/var/lib/docker/volumes/` | Directly maps a host path into the container |
| Portable and easier to back up via Docker CLI | Tightly coupled to host filesystem structure |
| Preferred for persistent application data | Useful for development (live code sync) |
| No dependency on host directory structure | Requires exact host path to exist |

This project uses **named Docker volumes** for the WordPress files and the MariaDB database, stored on the host VM at a defined path (e.g., `/home/<login>/data/`). This ensures data persists across container restarts and is managed cleanly by Docker.

---

## Instructions

### Prerequisites

- A virtual machine running Linux (Debian)
- Docker and Docker Compose installed
- `make` available on the system

### Configuration

1. Clone the repository:
   ```bash
   git clone 'the links in the evalsheet' inception
   cd inception
   ```

2. Create a `.env` file at the root , example of:
   ```env
   DOMAIN_NAME=arasoloa.42.fr
   MYSQL_DATABASE=wordpress
   MYSQL_USER=wpuser
   WP_ADMIN_USER=admin
   WP_ADMIN_EMAIL=admin@example.com
   ```

3. Add the secrets files under `secrets/`:
   ```bash
   mkdir -p secrets
   echo "your_db_password"   > secrets/mysql_pass.txt
   echo "your_root_password" > secrets/mysql_root_pass.txt
   echo "your_wp_password" > secrets/wp_user_pass.txt
   echo "your_wp_admin_password" > secrets/wp_admin_pass.txt
   ```

4. Add your domain to `/etc/hosts` on your host machine:
   ```
   127.0.0.1   arasoloa.42.fr
   ```

### Build & Run

```bash
make  # Creates the local data directories for MariaDB and WordPress
      # Build images and start all containers

make down   # Stop and remove containers

make logsmariadb  # Displays the logs for the MariaDB container.

make logswordpress   # Displays the logs for the Wordpress container.

make logsnginx # Displays the logs for the Nginx container.

make clean  # Stops containers and removes all associated Docker images

make fclean # Deletes all persistent data at $DATA_PATH and remove all unused Docker resources (images, networks, cache)

make re  # Full rebuild from scratch
```

The site will be available at: `https://arasoloa.42.fr`

---

## Resources

- [Docker official documentation](https://docs.docker.com/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress CLI documentation](https://developer.wordpress.org/cli/commands/)
- [How To Set Up Laravel, Nginx, and MySQL With Docker Compose on Ubuntu 20.04](https://www.digitalocean.com/community/tutorials/how-to-set-up-laravel-nginx-and-mysql-with-docker-compose-on-ubuntu-20-04)
- [Introduction to Docker Networking: Networking Basics, Workflow, Networking Commands](https://medium.com/@upGrad/introduction-to-docker-networking-workflow-networking-basics-networking-commands-5a62e745afad)
- [WordPress Deployment with NGINX, PHP-FPM and MariaDB using Docker Compose](https://medium.com/swlh/wordpress-deployment-with-nginx-php-fpm-and-mariadb-using-docker-compose-55f59e5c1a)
- [php-fpm configuration guide](https://www.php.net/manual/en/install.fpm.configuration.php)
- [WordPress with php-fpm and NGINX](https://wordpress.org/documentation/article/nginx/)
- [youtube](https://www.youtube.com/)

### AI Usage

AI was used in this project for the following tasks:

- **Documentation**: Generating the structure and content of `README.md`, `USER_DOC.md`, and `DEV_DOC.md`, which were then reviewed and adapted to match the actual project implementation.
- **Dockerfile troubleshooting**: Asking for explanations of specific Dockerfile directives and debugging entrypoint script issues.
- **Conceptual clarification**: Understanding differences between Docker volumes vs bind mounts, secrets vs environment variables.

AI was **not** used to write the core Dockerfiles, entrypoint scripts, or `docker-compose.yml` — these were written manually as required by the 42 project rules.
