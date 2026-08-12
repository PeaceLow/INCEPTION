#!/bin/sh

# Récupération des mots de passe depuis les secrets Docker
MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)

# S'assurer que le dossier du socket existe et a les bons droits
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Initialisation de la base si elle n'existe pas encore
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "Initialisation de la base de données..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null

    # Démarrer temporairement mariadb pour configurer les utilisateurs
    mysqld --user=mysql --bootstrap << EOF
USE mysql;
FLUSH PRIVILEGES;

-- Modification du mot de passe root
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';

-- Création de la base de données pour WordPress
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

-- Création de l'utilisateur WordPress et attribution des droits
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

FLUSH PRIVILEGES;
EOF
    echo "Base de données configurée avec succès."
fi

# Lancer MariaDB au premier plan (pas de daemon en arrière-plan)
exec mysqld --user=mysql
