#!/bin/bash
set -ex
set -a
source .env

# Actualizamos los paqeutes
apt update 

# Instalamos Nginx
apt install nginx -y

# Desactivamos el sitio por defecto de Nginx
if [ -L /etc/nginx/sites-enabled/default ]; then
    unlink /etc/nginx/sites-enabled/default
fi

# Sustituimos las variables de entorno en el archivo de configuración del balanceador de carga y lo copiamos a la ubicación adecuada
envsubst '${IP_FRONTEND_1} ${IP_FRONTEND_2} ${LETS_ENCRYPT_DOMAIN}' < ../conf/load-balancer.conf.template > /etc/nginx/sites-available/${LETS_ENCRYPT_DOMAIN}.conf

# Creamos un enlace simbólico para habilitar el sitio
ln -sf /etc/nginx/sites-available/${LETS_ENCRYPT_DOMAIN}.conf /etc/nginx/sites-enabled/${LETS_ENCRYPT_DOMAIN}.conf

# Recargamos Nginx para aplicar los cambios
systemctl reload nginx