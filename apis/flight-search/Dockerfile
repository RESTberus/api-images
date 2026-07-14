FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN mkdir -p /api /infrastructure /data/db

# Install the JDK and MongoDB 6.0 (the API's own database, started in-container)
RUN apt-get update && \
    apt-get -y upgrade && \
    apt-get -y install \
        openjdk-21-jdk \
        curl \
        gnupg \
        ca-certificates && \
    curl -fsSL https://www.mongodb.org/static/pgp/server-6.0.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-6.0.gpg && \
    echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-6.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/6.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-6.0.list && \
    apt-get update && \
    apt-get -y install mongodb-org && \
    apt-get -y autoremove && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY ./apis/flight-search/flightsearchapi.jar /api/flightsearchapi.jar
COPY ./apis/flight-search/classes/ /api/classes/
COPY ./apis/flight-search/database/ /api/database/

# This API is Java 21 bytecode, which only JaCoCo 0.8.11+ can instrument and analyze.
# 0.8.7 is baked as well so the version stays switchable from the chart without a rebuild.
COPY ./infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar /infrastructure/jacoco/
COPY ./infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar /infrastructure/jacoco/
COPY ./infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar /infrastructure/jacoco/
COPY ./infrastructure/jacoco/org.jacoco.cli-0.8.12-nodeps.jar /infrastructure/jacoco/

# The agent the JVM loads and the CLI restberus execs to read its dump must be the same
# version. Declaring both here keeps that pairing with the image that knows its bytecode.
ENV JACOCO_AGENT=/infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar \
    JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-0.8.12-nodeps.jar

EXPOSE 8080 12345 27017

# The chart overrides this via values.yaml services.flight-search.command
# (start mongod, then the instrumented JVM). Kept as a sane standalone default
# so the image is runnable on its own.
CMD ["sh", "-c", "mkdir -p /data/db && mongod --fork --logpath /var/log/mongodb.log --dbpath /data/db && mongosh flightdatabase /api/database/init-mongo.js && java -javaagent:$JACOCO_AGENT=includes=*,output=tcpserver,port=12345,address=* -Dfile.encoding=UTF-8 -Dspring.data.mongodb.host=localhost -Dspring.data.mongodb.port=27017 -Dspring.data.mongodb.database=flightdatabase -jar /api/flightsearchapi.jar"]
