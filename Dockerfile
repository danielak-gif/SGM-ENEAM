FROM php:8.4-cli

# Installation des dépendances système, extensions PHP MySQL et Node.js pour Vite
RUN apt-get update && apt-get install -y \
    git unzip curl libpng-dev libonig-dev libxml2-dev zip libzip-dev ca-certificates nodejs npm \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip

# Installation de Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY . .

# Installation des dépendances PHP (sans dev) et build des assets Vite
RUN composer install --no-dev --optimize-autoloader --no-interaction
RUN if [ -f package.json ]; then npm install && npm run build; fi

# Permissions des dossiers Laravel
RUN chmod -R 777 storage bootstrap/cache

EXPOSE 8000

# Démarrage : nettoyage cache, lien storage et lancement serveur
CMD php artisan config:clear && \
    php artisan storage:link || true && \
    php artisan serve --host=0.0.0.0 --port=8000
