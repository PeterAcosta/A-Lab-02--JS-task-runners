#!/bin/bash


DOMAIN_NAME="test.local"
DOMAIN_DIR="/var/www/test"


# Keep the development key inside this container, never in the image.
cert_dir=/x-include/Certificado-autofirmado
key="$cert_dir/$DOMAIN_NAME.key"
cert="$cert_dir/$DOMAIN_NAME.pem"
if [[ ! -s "$key" || ! -s "$cert" ]] || ! openssl x509 -in "$cert" -noout -checkend 86400 >/dev/null; then
    install -d -m 700 "$cert_dir" || exit 1
    openssl req -x509 -newkey rsa:2048 -noenc -days 365 \
        -subj "/CN=$DOMAIN_NAME" \
        -addext "subjectAltName=DNS:$DOMAIN_NAME,DNS:www.$DOMAIN_NAME" \
        -addext "basicConstraints=critical,CA:FALSE" \
        -keyout "$key" -out "$cert" || exit 1
fi

# Initialize the log directory on first startup.
if [ -f '/tmp/00-nginx-docker-init.log' ]; then
    # Primera vez que corre

    mv /tmp/00-nginx-docker-init.log /var/log/nginx/00-nginx-docker-init.log
    echo -e $(date +"1a- %Y-%m-%d  %A  %T - Entrypoint : moviendo 00-nginx-docker-init.log")  >> /var/log/nginx/00-nginx-docker-init.log



    chown -R www-data:www-data "$DOMAIN_DIR"
    echo -e $(date +"1b- %Y-%m-%d  %A  %T - Entrypoint : chown -R www-data:www-data $DOMAIN_DIR")  >> /var/log/nginx/00-nginx-docker-init.log

    

    # sleep 1
else 
    echo -e $(date +"\n1 - %Y-%m-%d  %A  %T - Entrypoint : starting")  >> '/var/log/nginx/00-nginx-docker-init.log'
fi


regla="\e[0;34m---------------------------------------------------------------------------\e[0m"
echo -e $regla 

## CRON
service cron restart 
echo -e $(date +"2 - %Y-%m-%d  %A  %T - Entrypoint : restarted cron")  >> '/var/log/nginx/00-nginx-docker-init.log'



# logrotate -f /etc/logrotate.conf  ## con -f fuerza a rotar
# logrotate /etc/logrotate.conf     ## sin -f no fuerza a rotar




echo -e $(date +"3 - %Y-%m-%d  %A  %T - Entrypoint : starting nginx")  >> '/var/log/nginx/00-nginx-docker-init.log'

exec nginx -g "daemon off;"
