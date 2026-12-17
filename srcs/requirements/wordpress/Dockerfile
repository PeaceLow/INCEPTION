FROM debian:bookworm

# Installation de PHP-FPM, des extensions PHP et des utilitaires requises
RUN apt-get update && apt-get install -y \
    php-fpm \
    php-mysql \
    php-zip \
    mariadb-client \
    curl \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Installation de WP-CLI pour administrer WordPress en ligne de commande
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Configuration de la racine du site
WORKDIR /var/www/wordpress

# Copie des configurations
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/auto_config.sh /usr/local/bin/auto_config.sh
RUN chmod +x /usr/local/bin/auto_config.sh

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/auto_config.sh"]
