FROM registry.cn-shenzhen.aliyuncs.com/yj_space/java_runtime
ARG JAR_NAME
ENV LOG_OUTPUT=file \
    LOG_FILE_PATH=./logs \
    JAVA_OPTS="" \
    CMD_ARGS=""

ENV HEAP_OPTS="-Xmx256m -Xms128m"
ENV NO_HEAP_OPTS="-XX:MaxDirectMemorySize=128m \
    -XX:MaxMetaspaceSize=128m \
    -XX:ReservedCodeCacheSize=128m \
    -Xss256k"
ENV JVM_OPTS="-XX:MaxGCPauseMillis=200 -XX:InitiatingHeapOccupancyPercent=45 -XX:MaxTenuringThreshold=4"
ENV INTERNAL_JVM_OPTS="-XX:+UseG1GC -XX:+UseStringDeduplication \
    -XX:+ParallelRefProcEnabled -XX:+AlwaysPreTouch \
    -XX:+UseContainerSupport \
    -XX:HeapDumpPath=$LOG_FILE_PATH -XX:+HeapDumpOnOutOfMemoryError \
    -XshowSettings:vm -Xloggc:$LOG_FILE_PATH/gc.log -XX:+PrintGCDetails -XX:+PrintGCDateStamps -XX:+PrintAdaptiveSizePolicy -XX:+PrintTenuringDistribution"

RUN if [ "${JAR_NAME#*ws}" != "$JAR_NAME" ]; then \
      apt-get update && apt-get install -y --no-install-recommends ffmpeg && \
      rm -rf /var/lib/apt/lists/*; \
    fi

ENV SERVER_PORT=8080
ENV REMOTE_DEBUG_PORT=5005

WORKDIR /app
COPY $JAR_NAME .

CMD if [ "$REMOTE_DEBUG" == "true" ]; then \
        JVM_OPTS="-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=$REMOTE_DEBUG_PORT $JVM_OPTS"; \
    fi;\
    exec java $HEAP_OPTS $NO_HEAP_OPTS $JVM_OPTS $INTERNAL_JVM_OPTS $JAVA_OPTS \
    -Dlogger.appName.enabled=false \
    -Djava.awt.headless=true \
    -Dlog4j2.formatMsgNoLookups=true \
    -Dfile.encoding=UTF-8 -Dsun.jnu.encoding=UTF-8 \
    -Djava.security.egd=file:/dev/./urandom \
    -jar $(find . -name "*.jar" | head -n 1) $CMD_ARGS \
    > /dev/null 2> $LOG_FILE_PATH/stderr.log

HEALTHCHECK --interval=10s --timeout=1s --retries=3 --start-period=30s \
    CMD bash -c "echo > /dev/tcp/localhost/$SERVER_PORT"
