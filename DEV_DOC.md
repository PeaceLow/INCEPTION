# DEVELOPER DOCUMENTATION — Inception Stack

This document provides technical and developer-oriented instructions for building, managing, inspecting, and troubleshooting the multi-container Docker infrastructure deployed for the **Inception** project, in strict accordance with the 42 curriculum requirements and evaluation guidelines.

---

## 1. Project Architecture & Components

The infrastructure is fully virtualized inside a dedicated Debian Virtual Machine and orchestrated using Docker Compose. It consists of three custom-built services isolated on a private bridge network (`inception_network`):

- **NGINX**: Serves as the sole entry point of the infrastructure. It listens strictly on port `443` using secure TLSv1.2 or TLSv1.3 protocols, forwarding dynamic PHP requests to WordPress.
- **WordPress + PHP-FPM**: Handles dynamic PHP execution via PHP-FPM listening on internal port `9000`, without any embedded NGINX server.
- **MariaDB**: An isolated relational database management system running on internal port `3306`, storing WordPress data securely.

---

## 2. Environment Setup & Prerequisites

### Host System Requirements
- **Host Operating System**: Debian Virtual Machine running on VirtualBox.
- **Required Packages on Host VM**:
  ```bash
  sudo apt update && sudo apt install -y docker-ce docker-compose-plugin make build-essential
Local Domain Redirection: Ensure /etc/hosts maps your domain name to the loopback address:

Plaintext
127.0.0.1 avauclai.42.fr
Repository Structure
All configuration files required for the application must reside within the srcs folder, and a Makefile must be located at the root of the repository:

Plaintext
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── .gitignore
├── secrets/
│   ├── db_root_password.txt
│   ├── db_password.txt
│   └── credentials.txt
└── srcs/
    ├── .env
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/
        │   │   └── 50-server.cnf
        │   └── tools/
        │       └── init_db.sh
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/
        │   │   └── nginx.conf
        │   └── tools/
        │       └── setup_ssl.sh
        └── wordpress/
            ├── Dockerfile
            ├── conf/
            │   └── www.conf
            └── tools/
                └── auto_config.sh
3. Build & Stack Management (Makefile)
The root Makefile automates all operations regarding directory creation, secret initialization, image building, and container management.

Build and Start Stack:

Bash
make
(Creates host data directories, initializes default secret files if missing, builds custom images from debian:bookworm without using the latest tag, and starts containers in detached mode).

Stop Services (without removing containers):

Bash
make stop
Start Stopped Services:

Bash
make start
Check Container Status:

Bash
make status
Tear Down Stack:

Bash
make down
Full Reset (Cleanup containers, networks, images, and host volume data):

Bash
make fclean
4. Configuration Details & Security
A. Environment Variables (srcs/.env)
Non-sensitive configuration parameters are stored in srcs/.env and version-controlled:

Extrait de code
DOMAIN_NAME=avauclai.42.fr
MYSQL_DATABASE=wordpress_db
MYSQL_USER=wp_user
WP_TITLE=Inception_42
WP_ADMIN_USER=avauclai_boss
WP_ADMIN_EMAIL=avauclai@student.42.fr
WP_USER=student
WP_USER_EMAIL=student@student.42.fr
B. Docker Secrets (secrets/)
Sensitive credentials (database root passwords, database user passwords, and WordPress admin credentials) are stored as individual text files inside the secrets/ directory and injected securely into containers at runtime via /run/secrets/. These files are strictly excluded from Git via .gitignore.

C. Data Persistence
To comply with the requirement prohibiting standard bind mounts in container service definitions, the project uses Docker Named Volumes configured with local driver options pointing to host directories:

WordPress Files: /home/avauclai/data/wordpress

MariaDB Database: /home/avauclai/data/mariadb

5. Troubleshooting & Inspection
Inspect Container Logs:

Bash
docker logs nginx
docker logs wordpress
docker logs mariadb
Access Container Shell:

Bash
docker exec -it nginx bash
docker exec -it wordpress bash
docker exec -it mariadb bash
Verify TLS Configuration:

Bash
curl -v -k [https://avauclai.42.fr](https://avauclai.42.fr)