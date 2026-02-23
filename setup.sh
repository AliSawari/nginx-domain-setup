echo "******* Starting setup.sh *******"
echo "for domain: $1"

# Check if running as root/sudo
if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run with sudo privileges"
    echo "Please run: sudo ./nginx-setup.sh <domain>"
    exit 1
fi


echo "Installing dependencies"
apt update
apt install -y nginx
apt install -y certbot python3-certbot-nginx 
apt install -y curl



echo "Creating directory for $1"
mkdir -p /var/www/$1/html

echo "Setting ownership and permissions for $1"
chown -R $USER:$USER /var/www/$1/html

echo "Setting permissions for $1"
chmod -R 755 /var/www/$1/html

echo "Creating index.html for $1"
echo "<html>
    <head>
        <title>Welcome to $1!</title>
    </head>
    <body>
        <h1>Success!  The $1 server block is working!</h1>
    </body>
</html>" > /var/www/$1/html/index.html


echo "Creating nginx sites directories if they don't exist"
mkdir -p /etc/nginx/sites-available
mkdir -p /etc/nginx/sites-enabled


echo "backing up nginx.conf to nginx.conf.backup"
cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.backup

echo "creating new nginx.conf"
echo "worker_processes  auto;

error_log  /var/log/nginx/error.log notice;
pid        /run/nginx.pid;


events {
    worker_connections  4096;
}


http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    log_format  main  '$remote_addr - $remote_user [$time_local] "$request" '
                      '$status $body_bytes_sent "$http_referer" '
                      '"$http_user_agent" "$http_x_forwarded_for"';

    access_log  /var/log/nginx/access.log  main;

    sendfile        on;
    #tcp_nopush     on;

    keepalive_timeout  65;

    #gzip  on;

    server {
        listen 80;
        listen [::]:80;
        server_name $1 www.$1;

        root /var/www/$1/html;
        index index.html index.htm index.nginx-debian.html;
        server_name $1 www.$1;

        location / {
            try_files $uri $uri/ =404;
        }
    }
}" > /etc/nginx/nginx.conf





echo "Creating server block for $1"
echo "server {
        listen 80;
        listen [::]:80;

        root /var/www/$1/html;
        index index.html index.htm index.nginx-debian.html;

        server_name $1 www.$1;

        location / {
                try_files $uri $uri/ =404;
        }
}" > /etc/nginx/sites-available/$1


ln -s /etc/nginx/sites-available/$1 /etc/nginx/sites-enabled/

echo "Testing nginx configuration"
nginx -t

echo "Restarting nginx"
systemctl restart nginx

# echo "Setting up certbot"
# sudo certbot --nginx -d $1

echo "Done"
