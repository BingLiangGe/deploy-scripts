FROM nginx:latest
MAINTAINER mike <mail.mikejoe@qq.com>

RUN rm -rf /usr/share/nginx/html/*
COPY dist/  /usr/share/nginx/html
COPY deploy-scripts/app/mosstalk-admin-web/nginx.conf /etc/nginx/conf.d/default.conf

WORKDIR /usr/share/nginx/html
