# USER_DOC — User Documentation

## Overview of Services

This project runs a containerized web stack made up of three services:

| Service | Role |
|---|---|
| **NGINX** | Web server and reverse proxy — the only public entry point, accessible over HTTPS (port 443) |
| **WordPress** | Content Management System — the website and admin panel |
| **MariaDB** | Relational database — stores all WordPress content and settings |

All three services run as Docker containers on the same machine and communicate with each other over a private internal network.

<p align="center">
  <img src="https://user-images.githubusercontent.com/51337012/136004771-f155cfa6-385e-4d5c-8c1c-a7fdd08df060.png" />
 </p>


---


## Starting and Stopping the Project

### Start the project

From the root of the repository:

```bash
make
```

This will build all Docker images (if not already built) and start all containers and creates the local data directories for MariaDB and WordPress.

### Stop the project

```bash
make down
```

This stops and removes all running containers. Your data (database, WordPress files) is preserved in Docker volumes and will be available next time you start the project.

### Full cleanup (removes all data)

```bash
make fclean
```

> ⚠️ This removes containers, images, **and volumes**. All WordPress content and database data will be lost.

### Restart the project

```bash
make re
```

Full rebuild from scratch

---

## Accessing the Website

Once the project is running, open your browser and navigate to:

```
https://arasoloa.42.fr
```

> If you see a certificate warning, this is expected — the project uses a self-signed TLS certificate. You can safely bypass the warning in your browser for local use.

The WordPress site will be displayed on the homepage.

---

## Accessing the Administration Panel

To manage the WordPress site, go to:

```
https://arasoloa.42.fr/wp-admin
```

Log in with the WordPress admin credentials defined during setup (see the **Credentials** section below).

From the admin panel you can:
- Create, edit, and publish posts and pages
- Manage plugins and themes
- Manage users
- Configure site settings

---

## Locating and Managing Credentials

### WordPress Admin

| Field | Value |
|---|---|
| URL | `https://arasoloa.42.fr/wp-admin` |
| Username | Defined in `.env` as `WP_ADMIN` |
| Password | Stored in `secrets/wp_admin_user.txt` |
| Email | Defined in `.env` as `WP_ADMIN_EMAIL` |

### Database (MariaDB)

| Field | Value |
|---|---|
| Database name | Defined in `.env` as `MYSQL_DATABASE` |
| App user | Defined in `.env` as `MYSQL_USER` |
| App password | Stored in `secrets/mysql_pass.txt` |
| Root password | Stored in `secrets/mysql_root_pass.txt` |

> Credentials are stored in the `secrets/` directory at the root of the project. **Never commit `.env` file and the `secrets/` directoryto a public repository.**

---

## Checking That Services Are Running

### View running containers

```bash
docker ps
```

You should see three containers running: one for `nginx`, one for `wordpress`, and one for `mariadb`.

### View container logs

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

### Check a specific service is healthy

```bash
# Test NGINX is responding
curl -k https://arasoloa.42.fr

# Check MariaDB is up (from inside the container)
docker exec -it mariadb bash
mysql -u root -p
```

### Check volumes exist and contain data

```bash
docker volume ls
```

You should see volumes for WordPress files and the MariaDB database.
