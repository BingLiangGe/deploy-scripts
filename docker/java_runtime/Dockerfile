FROM eclipse-temurin:8-jdk-noble
MAINTAINER mike <mail.mikejoe@qq.com>
ENV TZ=Asia/Shanghai \
    LANG=zh_CN.UTF-8 \
    LANGUAGE=zh_CN:zh \
    LC_ALL=zh_CN.UTF-8 \
    DEBIAN_FRONTEND=noninteractive

COPY libEnDeSDK.so /home/lib/
#COPY fonts/*.ttf /usr/share/fonts/oppo-sans/

RUN sed -i 's@//.*archive.ubuntu.com@//mirrors.aliyun.com@g' /etc/apt/sources.list.d/ubuntu.sources &&\
    sed -i 's@//security.ubuntu.com@//mirrors.aliyun.com@g' /etc/apt/sources.list.d/ubuntu.sources &&\
    sed -i 's@//ports.ubuntu.com@//mirrors.aliyun.com@g' /etc/apt/sources.list.d/ubuntu.sources &&\
	apt-get update &&\
    # 安装基础工具
	apt-get install -y --no-install-recommends iputils-ping \
    # 安装字体
    fonts-noto fonts-noto-cjk &&\
    # 刷新字体缓存
    fc-cache -fv &&\
    # 设置语言
    localedef -i zh_CN -c -f UTF-8 -A /usr/share/locale/locale.alias zh_CN.UTF-8 &&\
    locale-gen zh_CN.UTF-8 &&\
    # 清理临时文件
    apt-get autoremove -y &&\
    apt-get clean &&\
    rm -rf /var/lib/apt/lists/*
