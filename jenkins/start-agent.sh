#!/bin/bash
JENKINS_URL=http://jks.hezehai.com:2222/
JENKINS_AGENT_NAME=公司内网-dev
JENKINS_SECRET=77e255ad2ce7ea1646e2592fdb7a2b976d92c970ab0aa25a6bee3465187b843b

JENKINS_AGENT_WORKDIR="$HOME/tools/jenkins"
JENKINS_AGENT_JAR_URL=$JENKINS_URL/jnlpJars/agent.jar
JAVA_BIN=$PWD/jdk11/bin

if [ ! -x $JAVA_BIN/java ]; then
   [ -d $PWD/jdk11 ] || mkdir $PWD/jdk11
   wget -O jdk11.tar.gz https://mirrors.huaweicloud.com/openjdk/11.0.2/openjdk-11.0.2_linux-x64_bin.tar.gz \
    && tar -zxf jdk11.tar.gz --strip-components=1 -C jdk11 \
    && rm -rf jdk11.tar.gz
fi

if [ ! -f $PWD/agent.jar ]; then
   curl -sO $JENKINS_AGENT_JAR_URL
fi


$JAVA_BIN/jps -l | grep agent.jar | awk '{print $1}' | xargs -r kill -9

url_encode() {
  local data="$@"
  local encoded=""
  for ((i=0; i<${#data}; i++)); do
    c="${data:i:1}"
    case "$c" in
      [a-zA-Z0-9.~_-]) encoded+="$c" ;;
      *) encoded+=$(printf '%%%02X' "'$c") ;;
    esac
  done
  echo "$encoded"
}

nohup $JAVA_BIN/java -jar agent.jar \
  -url $JENKINS_URL \
  -secret $JENKINS_SECRET \
  -name "$(url_encode $JENKINS_AGENT_NAME)" \
  -workDir "$JENKINS_AGENT_WORKDIR" \
  > agent.log 2>&1 &

sleep 3

echo "Starting jenkins agent server"
