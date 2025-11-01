# The image name must match what is referenced in your Kubernetes YAML.
IMAGE_NAME = 'rumsauce/test:php-fpm'
APP_PATH = '/var/www/html'

docker_build(
    IMAGE_NAME,
    context='.',
    # --- CRITICAL FOR SPEED ---
    live_update=[
        # 1. Sync all application files (Exclusions handled via .tiltignore file)
        # Changes to .php, .blade.php, .js, .css files will be near-instant.
        sync('.', APP_PATH),

        # 2. Sync the vendor directory (Composer dependencies)
        # We must sync vendor separately.
        sync('vendor', APP_PATH + '/vendor'),

        # 3. Restart the container only on critical changes (e.g., config changes)
        run('touch /var/www/html/public/index.php', trigger=['composer.json', 'composer.lock', 'docker-entrypoint.sh']),
    ]
)

# Load your Kubernetes deployment configuration
k8s_yaml('../../deployments/laravel/Deployment.yaml')

# Set up port forwarding for easy access
k8s_resource('laravel-php', port_forwards=80)
