# Inception - 42 Project

This project aims to broaden system administration knowledge by using Docker Compose to virtualize a multi-container infrastructure on a dedicated Debian Virtual Machine.

## Infrastructure Overview

- **NGINX**: Single entry point handling HTTPS requests on port 443 with TLSv1.2/TLSv1.3.
- **WordPress**: Web application served via PHP-FPM on port 9000.
- **MariaDB**: Isolated database management system running on port 3306.

All services are built using custom Dockerfiles based on `debian:bookworm`.

## Structure

.
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/
│   ├── db_root_password.txt
│   ├── db_password.txt
│   └── credentials.txt
└── srcs/
├── .env
├── docker-compose.yml
└── requirements/
├── mariadb/
├── nginx/
└── wordpress/
