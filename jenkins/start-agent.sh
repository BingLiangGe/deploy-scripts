#!/bin/bash

JNLP_URL=http://47.112.130.100:18080/computer/%E6%96%B0%E8%AF%91%2D%E5%BE%AE%E8%BD%AF%E4%BA%91/jenkins-agent.jnlp
SECRET=85ab305b40125972530717c7e113af4f3a3b91679f898284937b2dc8e352df15
WORK_DIR="/mnt/jenkins"

AGENT_JAR_URL=http://47.112.130.100:18080/jnlpJars/agent.jar
JAVA_BIN=$PWD/jdk11/bin

if [ ! -x $JAVA_BIN/java ]; then
   [ -d $PWD/jdk11 ] || mkdir $PWD/jdk11
   wget -O jdk11.tar.gz https://mirrors.huaweicloud.com/openjdk/11.0.2/openjdk-11.0.2_linux-x64_bin.tar.gz \
    && tar -zxf jdk11.tar.gz --strip-components=1 -C jdk11 \
    && rm -rf jdk11.tar.gz
fi

if [ ! -f $PWD/agent.jar ]; then
   curl -sO $AGENT_JAR_URL
fi


$JAVA_BIN/jps -l | grep agent.jar | awk '{print $1}' | xargs -r kill -9


nohup $JAVA_BIN/java -jar agent.jar \
  -jnlpUrl $JNLP_URL \
  -secret $SECRET \
  -workDir $WORK_DIR \
  > agent.log 2>&1 &

sleep 3

echo "Starting jenkins agent server"