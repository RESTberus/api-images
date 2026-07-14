FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN mkdir -p /api /infrastructure

# Install required packages (H2 runs in-process; no separate DB server needed)
RUN apt-get update && \
    apt-get -y upgrade && \
    apt-get -y install \
        openjdk-17-jdk \
        curl \
        wget && \
    apt-get -y autoremove && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY ./apis/pet-clinic/spring-petclinic-rest.jar /api/pet-clinic-sut.jar
COPY ./apis/pet-clinic/classes/ /api/classes/
COPY ./apis/pet-clinic/database/ /api/database/

# Bake JaCoCo 0.8.7 -- this matches restgym's own pet-clinic entrypoint,
# which instruments this API's (Java 17-compiled) classes with 0.8.7.
COPY ./infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar /infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar
COPY ./infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar /infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

# The agent the JVM loads and the CLI restberus execs to read its dump must be the same
# version. Declaring both here keeps that pairing with the image that knows its bytecode.
ENV JACOCO_AGENT=/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar \
    JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

EXPOSE 8080 12345

CMD ["sh", "-c", "java -javaagent:$JACOCO_AGENT=includes=org.springframework.samples.petclinic.*,output=tcpserver,port=12345,address=* -XX:+UseContainerSupport -XX:MaxRAMPercentage=70.0 -Dfile.encoding=UTF-8 -Dserver.port=8080 -Dspring.profiles.active=h2,spring-data-jpa -jar /api/pet-clinic-sut.jar"]
