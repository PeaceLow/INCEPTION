#!/bin/sh


# Récupération des mots de passe depuis les secrets
MYSQL_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/credentials)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

# Attendre que MariaDB soit opérationnelle sur le port 3306
echo "En attente de MariaDB..."
while ! mariadb -h mariadb -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" -e "USE ${MYSQL_DATABASE};" > /dev/null 2>&1; do
    sleep 2
done
echo "MariaDB est prete !"

cd /var/www/wordpress

# Telecharger et installer WordPress si ce n'est pas deja fait
if [ ! -f wp-config.php ]; then
    # Télécharger le cœur de WordPress via wp-cli
    wp core download --allow-root

    # Creer le fichier wp-config.php connecte MariaDB
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root

    # Installer le site WordPress et creer le compte Administrateur
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root

    # Creer le second utilisateur (non-admin exige par le sujet)
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=author \
        --allow-root
fi

# Creer le dossier pour le runtime php-fpm si necessaire
mkdir -p /run/php

# Lancer php-fpm au premier plan
exec php-fpm8.2 -F
