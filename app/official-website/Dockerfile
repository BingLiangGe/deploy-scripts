FROM node:18-alpine
MAINTAINER main.mikejoe@qq.com

WORKDIR /app
COPY . .

RUN npm install --registry=https://registry.npmmirror.com && npm run build

ENV PORT=3000
EXPOSE $PORT

CMD npm run start
