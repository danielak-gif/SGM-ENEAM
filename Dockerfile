FROM serversideup/php:8.4-cli

USER root
RUN apt-get update && apt-get install -y nodejs npm && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html
COPY . .

# Installation des dépendances PHP (sans dev) et build des assets Vite
RUN composer install --no-dev --optimize-autoloader --no-interaction
RUN if [ -f package.json ]; then npm install && npm run build; fi

# Permissions des dossiers Laravel
RUN chmod -R 777 storage bootstrap/cache

EXPOSE 8000

# Démarrage : nettoyage cache, lien storage et lancement serveur
CMD ["sh", "-c", "php artisan config:clear && php artisan storage:link || true && php artisan serve --host=0.0.0.0 --port=8000"]
