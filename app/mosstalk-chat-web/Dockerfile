FROM nginx:latest
MAINTAINER mike <mail.mikejoe@qq.com>

COPY dist/  /usr/share/nginx/html/dist
COPY deploy-scripts/app/mosstalk-chat-web/nginx.conf /etc/nginx/conf.d/default.conf

WORKDIR /usr/share/nginx/html
