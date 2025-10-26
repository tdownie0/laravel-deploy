#!/bin/sh
set -e

# Ensure Laravel storage and cache directories are writable by the webserver user.
# This is safe even when the project directory is a bind mount from the host.
chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache || true
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache || true

# If arguments were provided (CMD), run them. Otherwise, fall back to php-fpm in
# the foreground so the container remains running.
if [ "$#" -gt 0 ]; then
	exec "$@"
else
	# Try common php-fpm commands; -F keeps it in the foreground
	if command -v php-fpm >/dev/null 2>&1; then
		exec php-fpm -F
	elif command -v php-fpm8.4 >/dev/null 2>&1; then
		exec php-fpm8.4 -F
	else
		echo "No CMD provided and php-fpm binary not found. Exiting." >&2
		exit 1
	fi
fi
