#!/bin/bash

WP_PATH="/var/www/wordpress"
MYSQL_PASSWORD=$(cat /run/secrets/mysql_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_pass)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_pass)

echo "Waiting for MariaDB..."
while ! mysqladmin ping -h mariadb -P 3306 -u $MYSQL_USER -p$MYSQL_PASSWORD --silent 2>/dev/null; do
    sleep 2
done
echo "MariaDB is ready!"

if [ ! -f "$WP_PATH/wp-config.php" ]; then

    wp core download \
        --path=$WP_PATH \
        --locale=fr_FR \
        --allow-root

    wp config create \
        --path=$WP_PATH \
        --dbname=$MYSQL_DATABASE \
        --dbuser=$MYSQL_USER \
        --dbpass=$MYSQL_PASSWORD \
        --dbhost=mariadb:3306 \
        --allow-root

    wp core install \
        --path=$WP_PATH \
        --url=$DOMAIN_NAME \
        --title="Inception" \
        --admin_user=$WP_ADMIN \
        --admin_password=$WP_ADMIN_PASSWORD \
        --admin_email=$WP_ADMIN_EMAIL \
        --allow-root

    wp user create \
        --path=$WP_PATH \
        $WP_USER $WP_USER_EMAIL \
        --role=author \
        --user_pass=$WP_USER_PASSWORD \
        --allow-root

fi

exec $(find /usr/sbin -name "php-fpm*" | head -1) -F