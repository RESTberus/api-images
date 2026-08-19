#!/bin/bash
set -e

echo "=== Starting Kafka Embedded Stack for kafka-rest-proxy ==="

KAFKA_CONFIG=/api/server.properties

kafka-storage format -t "$KAFKA_CLUSTER_ID" -c "$KAFKA_CONFIG" || true
kafka-server-start "$KAFKA_CONFIG" > /tmp/kafka.log 2>&1 &

for i in {1..60}; do
    if kafka-broker-api-versions --bootstrap-server localhost:19092 > /dev/null 2>&1; then
        echo "Kafka ready"
        break
    fi
    sleep 2
done

schema-registry-start /etc/schema-registry/schema-registry.properties > /tmp/schema-registry.log 2>&1 &

for i in {1..30}; do
    if curl -sf http://localhost:8081/ > /dev/null 2>&1; then
        echo "Schema Registry ready"
        break
    fi
    sleep 2
done

echo "Starting Kafka REST Proxy with JaCoCo..."

export KAFKAREST_OPTS="-javaagent:$JACOCO_AGENT=includes=io.confluent.*,output=tcpserver,port=12345,address=* -Dfile.encoding=UTF-8"

exec kafka-rest-start /etc/kafka-rest/kafka-rest.properties
