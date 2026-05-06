# DEV_DOC — Developer Documentation

## Setting Up the Environment from Scratch

### Prerequisites

Ensure the following are installed on your machine (or VM):

| Tool | Minimum Version | Purpose |
|---|---|---|
| Docker | 20.10+ | Container runtime |
| Docker Compose | v2 (plugin) | Multi-container orchestration |
| make | any | Build automation |
| openssl | any | TLS certificate generation |

Install on Debian/Ubuntu:
```bash
sudo apt update
sudo apt install -y  make openssl
sudo apt install ca-certificates curl -y
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian trixie stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y
sudo usermod -aG docker $USER   # allow running docker without sudo (re-login required)
```

---

### Repository Structure

```
├── DEV_DOC.md
├── Makefile
├── README.md
├── secrets                       #not committed
│   ├── mysql_pass.txt
│   ├── mysql_root_pass.txt
│   ├── wp_admin_pass.txt
│   └── wp_user_pass.txt
├── srcs
│   ├── docker-compose.yml
│   ├── .env                      #not committed
│   └── requirements
│       ├── mariadb
│       │   ├── conf
│       │   │   └── server.cnf
│       │   ├── Dockerfile
│       │   ├── .dockerignore
│       │   └── tools
│       │       └── init_db.sh
│       ├── nginx
│       │   ├── conf
│       │   │   └── nginx.conf
│       │   ├── Dockerfile
│       │   └── .dockerignore
│       └── wordpress
│           ├── conf
│           │   └── www.conf
│           ├── Dockerfile
│           ├── .dockerignore
│           └── tools
│               └── init_wp.sh
└── USER_DOC.md

```

---

### Configuration Files

#### 1. `.env` file (root of the project)

Create this file manually — it is not tracked by Git:

```env
DOMAIN_NAME=arasoloa.42.fr

MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser

WP_ADMIN=admin
WP_ADMIN_EMAIL=admin@example.com
WP_USER=editor
WP_USER_EMAIL=editor@example.com
```

#### 2. `secrets/` directory (root of the project)

```bash
   mkdir -p secrets
   echo "your_db_password"   > secrets/mysql_pass.txt
   echo "your_root_password" > secrets/mysql_root_pass.txt
   echo "your_wp_password" > secrets/wp_user_pass.txt
   echo "your_wp_admin_password" > secrets/wp_admin_pass.txt
   ```

These files are mounted into containers at `/run/secrets/` and read by entrypoint scripts. They must **not** be committed to Git. Add them to `.gitignore`:

```
.env
secrets/
```

#### 3. TLS Certificate

NGINX requires a self-signed certificate. If your Dockerfile does not generate one automatically, create it manually:

```bash
mkdir -p srcs/requirements/nginx/certs
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout srcs/requirements/nginx/certs/nginx.key \
  -out srcs/requirements/nginx/certs/nginx.crt \
  -subj "/CN=arasoloa.42.fr"
```

#### 4. `/etc/hosts` (host machine)

Add this entry to resolve the domain locally:

```
127.0.0.1   arasoloa.42.fr
```

---

## Building and Launching the Project

### Full build and start

```bash
make
```

Internally, this runs:
```bash
docker compose -f srcs/docker-compose.yml --env-file .env up --build -d
```

This will:
1. Build all three custom Docker images
2. Create the Docker volumes (if they don't exist)
3. Create the custom Docker network
4. Start all containers in detached mode

### Rebuild a single service

```bash
docker compose -f srcs/docker-compose.yml build nginx
docker compose -f srcs/docker-compose.yml up -d --no-deps nginx
```

### Stop without removing data

```bash
make down
# or:
docker compose -f srcs/docker-compose.yml down
```

### Full teardown (removes volumes and images)

```bash
make fclean
# or manually:
docker compose -f srcs/docker-compose.yml down -v --rmi all
```

### Rebuild everything from scratch

```bash
make re
```

---

## Useful Container Management Commands

### View running containers and their status

```bash
docker ps
docker compose -f srcs/docker-compose.yml ps
```

### Follow live logs

```bash
docker logs -f nginx
docker logs -f wordpress
docker logs -f mariadb
```

### Open an interactive shell in a container

```bash
docker exec -it nginx sh
docker exec -it wordpress bash
docker exec -it mariadb bash
```

### Inspect a container's configuration

```bash
docker inspect <container_name>
```

### Check the Docker network

```bash
docker network ls
docker network inspect inception_network   # replace with actual network name
```

## Check TLS versions
```bash
curl -Ik --tls-max 1.1 https://arasoloa.42.fr
curl -Ik --tls-max 1.2 https://arasoloa.42.fr
curl -Ik --tls-max 1.2 https://arasoloa.42.fr
```
### List volumes

```bash
docker volume ls
docker volume inspect <volume_name>
```

---

## Data Storage and Persistence

### Where data lives on the host

Volumes are configured in `docker-compose.yml` to store data on the host VM at:

```
/home/arasoloa/data/wordpress/   ← WordPress uploaded files & wp-content
/home/arasoloa/data/mariadb/     ← MariaDB database files
```

### How persistence works

- **MariaDB**: The database files in `/var/lib/mysql` inside the container are mapped to the host path above. The database survives container restarts and rebuilds as long as the volume/host directory is not deleted.
- **WordPress**: Uploaded media and plugins in `/var/www/wordpress` are mapped similarly.

### Backing up data

```bash
# Backup the database
docker exec mariadb mariadb-dump -u root -p<root_password> wordpress > backup.sql

# Restore the database
docker exec -i mariadb mariadb -u root -p<root_password> wordpress < backup.sql
```

---

## Common Issues

| Issue | Likely Cause | Fix |
|---|---|---|
| NGINX returns 502 Bad Gateway | WordPress container not ready yet | Wait a few seconds and retry; check `docker logs wordpress` |
| MariaDB container exits immediately | Wrong secret file or missing init | Check `docker logs mariadb`; verify `secrets/` files exist |
| Site unreachable at domain | `/etc/hosts` not configured | Add `127.0.0.1 <login>.42.fr` to `/etc/hosts` |
| Volume data directory permission error | Host path doesn't exist or wrong owner | `mkdir -p /home/<login>/data/wordpress /home/<login>/data/mariadb` |
| TLS certificate not found | Cert not generated or wrong path in Dockerfile | Regenerate cert; verify `COPY` path in NGINX Dockerfile |
