FROM confluentinc/cp-kafka-rest:7.5.0 AS kafka-rest-base
FROM confluentinc/cp-kafka:7.5.0 AS kafka-base
FROM confluentinc/cp-schema-registry:7.5.0 AS schema-registry-base

FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV KAFKA_CLUSTER_ID=MkU3OEVBNTcwNTJENDM2Qk
ENV KAFKA_NODE_ID=1
ENV KAFKA_PROCESS_ROLES=broker,controller
ENV KAFKA_LISTENERS=PLAINTEXT://localhost:19092,CONTROLLER://localhost:19093
ENV KAFKA_ADVERTISED_LISTENERS=PLAINTEXT://localhost:19092
ENV KAFKA_CONTROLLER_QUORUM_VOTERS=1@localhost:19093
ENV KAFKA_CONTROLLER_LISTENER_NAMES=CONTROLLER
ENV KAFKA_LISTENER_SECURITY_PROTOCOL_MAP=CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT
ENV KAFKA_INTER_BROKER_LISTENER_NAME=PLAINTEXT
ENV KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR=1
ENV KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR=1
ENV KAFKA_TRANSACTION_STATE_LOG_MIN_ISR=1
ENV KAFKA_AUTO_CREATE_TOPICS_ENABLE=true
ENV KAFKA_LOG_DIRS=/var/lib/kafka/data
ENV KAFKA_REST_HOST_NAME=localhost
ENV KAFKA_REST_LISTENERS=http://0.0.0.0:8082
ENV KAFKA_REST_BOOTSTRAP_SERVERS=localhost:19092
ENV KAFKA_REST_SCHEMA_REGISTRY_URL=http://localhost:8081

RUN mkdir -p /api /infrastructure /var/lib/kafka/data

RUN apt-get update && \
    apt-get -y --no-install-recommends install openjdk-17-jre-headless curl wget unzip procps && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar /infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar
COPY infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar /infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar
COPY infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar /infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar
COPY infrastructure/jacoco/org.jacoco.cli-0.8.12-nodeps.jar /infrastructure/jacoco/org.jacoco.cli-0.8.12-nodeps.jar

# The agent the JVM loads (via KAFKAREST_OPTS in start-kafka-stack.sh) and the CLI
# restberus execs to read its dump must be the same version. The Confluent classes this
# instruments are Java 8 bytecode, so 0.8.7.
ENV JACOCO_AGENT=/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar \
    JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

COPY --from=kafka-base /usr/bin/kafka-* /usr/bin/
COPY --from=kafka-base /etc/kafka /etc/kafka
COPY --from=kafka-base /usr/share/java/kafka /usr/share/java/kafka
COPY --from=kafka-base /usr/share/java/cp-base-new /usr/share/java/cp-base-new
COPY --from=schema-registry-base /usr/share/java/schema-registry /usr/share/java/schema-registry
COPY --from=schema-registry-base /usr/share/java/confluent-common /usr/share/java/confluent-common
COPY --from=schema-registry-base /usr/share/java/confluent-telemetry /usr/share/java/confluent-telemetry
COPY --from=schema-registry-base /usr/share/java/rest-utils /usr/share/java/rest-utils
COPY --from=schema-registry-base /usr/share/java/kafka-serde-tools /usr/share/java/kafka-serde-tools
COPY --from=schema-registry-base /etc/schema-registry /etc/schema-registry
COPY --from=schema-registry-base /usr/bin/schema-registry-* /usr/bin/
COPY --from=kafka-rest-base /usr/share/java/kafka-rest-lib /usr/share/java/kafka-rest-lib
COPY --from=kafka-rest-base /etc/kafka-rest /etc/kafka-rest
COPY --from=kafka-rest-base /usr/bin/kafka-rest-* /usr/bin/

RUN mkdir -p /api/classes

RUN cd /api/classes && \
    unzip -q /usr/share/java/kafka-rest-lib/kafka-rest-*.jar 'io/confluent/**/*.class' || true

RUN cd /api/classes && \
    unzip -q /usr/share/java/rest-utils/rest-utils-*.jar 'io/confluent/**/*.class' || true

RUN chmod -R 755 /api/classes

COPY apis/kafka-rest-proxy/kafka-rest.properties /api/kafka-rest.properties
COPY apis/kafka-rest-proxy/schema-registry.properties /api/schema-registry.properties
COPY apis/kafka-rest-proxy/server.properties /api/server.properties
COPY apis/kafka-rest-proxy/start-kafka-stack.sh /usr/local/bin/start-kafka-stack.sh
RUN chmod +x /usr/local/bin/start-kafka-stack.sh

EXPOSE 8082 12345

CMD ["/usr/local/bin/start-kafka-stack.sh"]
