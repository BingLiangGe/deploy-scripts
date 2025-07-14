FROM openjdk:8-jre
ARG JAR_NAME
ENV TZ Asia/Shanghai
ENV SERVER_PORT=8080
ENV JVM_OPTS="-XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=/app/logs"

RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone
COPY libEnDeSDK.so /home/lib/

RUN mkdir /app
WORKDIR /app

ADD $JAR_NAME .

CMD exec java $JVM_OPTS $JAVA_OPTS \
    -Djava.awt.headless=true \
    -Dfile.encoding=UTF-8 -Dsun.jnu.encoding=UTF-8 \
    -Djava.security.egd=file:/dev/./urandom \
    -jar $(find . -name "*.jar" | head -n 1) \
    $CMD_ARGS > /dev/null

HEALTHCHECK --interval=10s --timeout=1s --retries=3 --start-period=30s \
    CMD bash -c "echo > /dev/tcp/localhost/$SERVER_PORT"
