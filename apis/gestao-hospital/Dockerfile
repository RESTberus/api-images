FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN mkdir -p /api /infrastructure /data/db

# Install required packages including MongoDB
RUN apt-get update && \
    apt-get -y upgrade && \
    apt-get -y install \
        openjdk-8-jdk \
        curl \
        wget \
        gnupg \
        ca-certificates && \
    curl -fsSL https://www.mongodb.org/static/pgp/server-6.0.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-6.0.gpg && \
    echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-6.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/6.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-6.0.list && \
    apt-get update && \
    apt-get -y install mongodb-org && \
    apt-get -y autoremove && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY ./apis/gestao-hospital/gestaohospitalar-0.0.1.jar /api/gestaohospitalar.jar
COPY ./apis/gestao-hospital/classes/ /api/classes/
COPY ./apis/gestao-hospital/database/ /api/database/
COPY ./infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar /infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar
COPY ./infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar /infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

# The agent the JVM loads and the CLI restberus execs to read its dump must be the same
# version. Declaring both here keeps that pairing with the image that knows its bytecode.
ENV JACOCO_AGENT=/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar \
    JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

# Seed MongoDB at build time so the runtime container only has to start
# mongod against the already-populated data files (mirrors the person-controller image).
RUN mongod --fork --logpath /var/log/mongodb.log --dbpath /data/db && \
    mongosh HospitalDB /api/database/init-mongo.js && \
    mongod --dbpath /data/db --shutdown

# Expose the API port and the JaCoCo agent tcpserver port
EXPOSE 8080 12345

CMD ["sh", "-c", "mongod --dbpath /data/db & java -javaagent:$JACOCO_AGENT=includes=*,output=tcpserver,port=12345,address=* -Dfile.encoding=UTF-8 -Dserver.port=8080 -Dspring.data.mongodb.host=localhost -Dspring.data.mongodb.port=27017 -Dspring.data.mongodb.database=HospitalDB -jar /api/gestaohospitalar.jar"]
