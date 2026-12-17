*This project has been created as part of the 42 curriculum by avauclai.*

# Inception

## Description

Inception sets up a small web infrastructure inside a virtual machine using **Docker** and **Docker Compose**. The goal is to learn system administration with containers: building your own images, wiring services together through a private network, persisting data with volumes, handling secrets and serving everything over TLS.

The stack runs three services, each in its own container built from `debian:bookworm` (the penultimate stable Debian release):

| Service     | Role                                                                 | Port (internal) |
|-------------|----------------------------------------------------------------------|-----------------|
| `nginx`     | Only entry point. Terminates TLS (TLSv1.2 / TLSv1.3 only), serves static files and forwards PHP requests to PHP-FPM. | 443 (published) |
| `wordpress` | WordPress + PHP-FPM, installed and configured automatically with WP-CLI. No web server inside. | 9000 |
| `mariadb`   | MariaDB database that stores the WordPress data.                     | 3306 |

```
browser ──HTTPS:443──▶ nginx ──FastCGI:9000──▶ wordpress ──SQL:3306──▶ mariadb
```

### Use of Docker and sources included

Each service has its own folder in `srcs/requirements/<service>/`:

- `Dockerfile`: installs the packages from the Debian repositories (no ready-made image is pulled).
- `conf/`: the configuration file copied into the image (`nginx.conf`, `www.conf`, `50-server.cnf`).
- `tools/`: the entrypoint script. It does the first-run setup (TLS certificate, database creation, WordPress installation), then uses `exec` to start the service in the foreground as PID 1, so the service receives signals (`docker stop`) correctly. No `tail -f`, `sleep infinity` or other infinite loop is used.

`srcs/docker-compose.yml` describes the services, the network, the two volumes and the secrets. The `Makefile` at the root creates the data folders, asks for the missing secrets and runs `docker compose up --build`.

### Main design choices

- **Debian bookworm** as base image: well-known package manager, stable versions of nginx, PHP 8.2 and MariaDB.
- **WP-CLI** to install WordPress non-interactively, so the site is ready without going through the installation page.
- **Two WordPress users**: an administrator (whose name does not contain "admin") and an author.
- **Self-signed certificate** generated at first start with `openssl`.
- `restart: always` so that containers restart after a crash.
- Images are named after their service (`nginx:inception`, `wordpress:inception`, `mariadb:inception`); the `latest` tag is never used.

### Virtual Machines vs Docker

A virtual machine emulates full hardware and runs its own kernel and operating system: it is strongly isolated but heavy (gigabytes, minutes to boot). A Docker container is an isolated process that shares the host kernel (isolation through namespaces, resource limits through cgroups): it is lightweight, starts in seconds and is easy to reproduce from a Dockerfile. The isolation is weaker than with a VM. In this project both are used: Docker runs inside a VM.

### Secrets vs Environment Variables

Environment variables are easy to use but visible to anyone who can run `docker inspect` or read `/proc/<pid>/environ`, and they often end up in logs. Docker secrets are mounted as files in `/run/secrets/` inside the container only. Here, non-sensitive settings (domain name, database name, user names) are in `srcs/.env`, and every password is a Docker secret stored in `secrets/`, which is ignored by git.

### Docker Network vs Host Network

With the host network, a container shares the network stack of the host: every port it opens is directly exposed and there is no isolation. With a user-defined bridge network (`inception_network`), the containers are on a private network, reach each other by service name through Docker's internal DNS (`wordpress:9000`, `mariadb:3306`) and are unreachable from outside unless a port is published. Only port 443 of nginx is published.

### Docker Volumes vs Bind Mounts

A bind mount maps an arbitrary host path into a container; it depends on the host's directory layout and is not managed by Docker. A named volume is created and managed by Docker (`docker volume ls`, `docker volume inspect`) and is referenced by name in the compose file. This project uses two **named volumes** (`mariadb_data` and `wordpress_data`) with the `local` driver, configured so that their data is stored in `/home/avauclai/data/` on the host, as the subject requires.

## Instructions

### Prerequisites

- A Debian virtual machine with Docker Engine, the Docker Compose plugin and `make`.
- The domain must point to the local machine. Add this line to `/etc/hosts`:

```
127.0.0.1 avauclai.42.fr
```

### Run

From the root of the repository:

```bash
make
```

On the first run, `make` asks for the four passwords (MariaDB root, MariaDB user, WordPress administrator, WordPress author) and stores them in `secrets/`. It then creates `/home/avauclai/data/{mariadb,wordpress}`, builds the images and starts the containers in the background.

Then open https://avauclai.42.fr (the browser warns about the self-signed certificate, which is expected).

### Other commands

```bash
make stop     # stop the containers
make start    # start the stopped containers
make status   # show the containers' state
make down     # remove the containers and the network
make fclean   # remove everything: containers, images, volumes and data in /home/avauclai/data
make re       # fclean + make
```

More details in [USER_DOC.md](USER_DOC.md) and [DEV_DOC.md](DEV_DOC.md).

## Resources

- Docker documentation: https://docs.docker.com/
- Compose file reference: https://docs.docker.com/reference/compose-file/
- Dockerfile best practices: https://docs.docker.com/build/building/best-practices/
- Docker secrets in Compose: https://docs.docker.com/compose/how-tos/use-secrets/
- NGINX documentation (SSL module, FastCGI): https://nginx.org/en/docs/
- MariaDB Knowledge Base: https://mariadb.com/kb/en/
- WP-CLI commands: https://developer.wordpress.org/cli/commands/
- PHP-FPM configuration: https://www.php.net/manual/en/install.fpm.configuration.php

### Use of AI

AI tools were used for:

- **Documentation**: help drafting and translating `README.md`, `USER_DOC.md` and `DEV_DOC.md`.
- **Troubleshooting**: explaining error messages while debugging the MariaDB initialisation script and the NGINX/PHP-FPM connection.
- **Review**: checking the project against the subject and the evaluation sheet (image names, secret handling, waiting for the database in the WordPress script).

All the code and configuration were reviewed, tested and are understood by the author.
