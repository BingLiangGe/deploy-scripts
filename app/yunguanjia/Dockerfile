FROM openjdk:8-jdk-alpine
ARG JAR_NAME
ENV TZ Asia/Shanghai
ENV SERVER_PORT=8080
ENV LOG_OUTPUT=file
ENV LOG_FILE_PATH=./logs
ENV JAVA_OPTS="-Xmx256m -Xms128m -XX:MaxMetaspaceSize=128m"
ENV JVM_OPTS="-XX:+UseContainerSupport -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=$LOG_FILE_PATH"

RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

WORKDIR /app
COPY $JAR_NAME .

CMD exec java $JVM_OPTS $JAVA_OPTS \
    -Dlogger.appName.enabled=false \
    -Djava.awt.headless=true \
    -Dlog4j2.formatMsgNoLookups=true \
    -Dfile.encoding=UTF-8 -Dsun.jnu.encoding=UTF-8 \
    -Djava.security.egd=file:/dev/./urandom \
    -jar $(find . -name "*.jar" | head -n 1) \
    > /dev/null 2> $LOG_FILE_PATH/stderr.log

HEALTHCHECK --interval=10s --timeout=1s --retries=3 --start-period=30s \
    CMD bash -c "echo > /dev/tcp/localhost/$SERVER_PORT"
