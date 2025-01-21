FROM alpine:3.18
MAINTAINER mike <mail.mikejoe@qq.com>
ENV LANG C.UTF-8

RUN alpine_version=`cat /etc/issue | head -1 | awk '{print $5}'` \
    && echo "https://mirrors.aliyun.com/alpine/v$alpine_version/main" > /etc/apk/repositories \
    && echo "https://mirrors.aliyun.com/alpine/v$alpine_version/community" >> /etc/apk/repositories \
#    && ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime \
#    && echo "Asia/Shanghai" > /etc/timezone \
    && apk update upgrade

# =================== install openjdk =================
ENV JAVA_HOME /usr/lib/jvm/java-1.8-openjdk/jre
ENV PATH $PATH:$JAVA_HOME/bin:/usr/lib/jvm/java-1.8-openjdk/bin

RUN { \
		echo '#!/bin/sh'; \
		echo 'set -e'; \
		echo; \
		echo 'dirname "$(dirname "$(readlink -f "$(which javac || which java)")")"'; \
	} > /usr/local/bin/docker-java-home \
	&& chmod +x /usr/local/bin/docker-java-home
RUN apk add --no-cache openjdk8-jre

# =================== install custom packages =================
RUN apk add --no-cache bash curl net-tools procps tzdata