FROM nginx:1.28

WORKDIR /usr/share/nginx/html

COPY aws-ecommerce-application/frontend/main/ .

COPY docker/frontend/google-store.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
