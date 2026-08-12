#!/bin/sh

# Attendre que MariaDB soit opérationnelle sur le port 3306
sleep 10

# Récupération des mots de passe depuis les secrets
MYSQL_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/credentials)

cd /var/www/wordpress

# Télécharger et installer WordPress si ce n'est pas déjà fait
if [ ! -f wp-config.php ]; then
    # Télécharger le cœur de WordPress via wp-cli
    wp core download --allow-root

    # Créer le fichier wp-config.php connecté à MariaDB
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root

    # Installer le site WordPress et créer le compte Administrateur
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root

    # Créer le second utilisateur (non-admin exigé par le sujet)
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --user_pass="${WP_ADMIN_PASSWORD}" \
        --role=author \
        --allow-root
fi

# Créer le dossier pour le runtime php-fpm si nécessaire
mkdir -p /run/php

# Lancer php-fpm au premier plan
exec php-fpm8.2 -F
