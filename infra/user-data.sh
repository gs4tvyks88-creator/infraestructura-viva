#!/bin/bash
# Arranque de la EC2 de aplicacion - Amazon Linux 2023 (usa dnf, no yum)
dnf update -y
dnf install -y httpd mariadb105        # servidor web + cliente MySQL
systemctl enable --now httpd
echo '<h1>ACME - Infraestructura Viva</h1>' > /var/www/html/index.html
# Prueba de conectividad a RDS (sustituir variables):
# mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" -e 'SHOW DATABASES;'
