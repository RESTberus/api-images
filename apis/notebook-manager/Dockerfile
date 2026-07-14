FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN mkdir /api && \
    mkdir /infrastructure

RUN apt update && \
    apt -y upgrade && \
    apt -y install openjdk-11-jdk mysql-server && \
    apt -y autoremove && \
    apt clean && \
    rm -rf /var/lib/apt/lists/*

COPY ./apis/notebook-manager/notebookmanager.jar /api/notebookmanager.jar
COPY ./apis/notebook-manager/classes/ /api/classes/
COPY ./apis/notebook-manager/database/ /api/database/
COPY ./infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar /infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar
COPY ./infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar /infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

# The agent the JVM loads and the CLI restberus execs to read its dump must be the same
# version. Declaring both here keeps that pairing with the image that knows its bytecode.
ENV JACOCO_AGENT=/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar \
    JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

# Seed the database at build time (mirrors restgym's blog image), so the
# chart's runtime command only has to start mysqld, not recreate the schema
# on every pod start.
RUN /etc/init.d/mysql start && \
    mysql --user=root -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'root123'; FLUSH PRIVILEGES;" && \
    mysql --user=root --password=root123 -e "CREATE DATABASE notebook_manager" && \
    mysql --user=root --password=root123 notebook_manager < /api/database/schema.sql && \
    mysql --user=root --password=root123 notebook_manager < /api/database/data.sql && \
    mysqladmin --user=root --password=root123 shutdown

EXPOSE 8080
EXPOSE 12345

CMD ["sh", "-c", "service mysql start && java -javaagent:$JACOCO_AGENT=includes=*,output=tcpserver,port=12345,address=* -XX:+UseContainerSupport -XX:MaxRAMPercentage=70.0 -Dfile.encoding=UTF-8 -Dspring.datasource.url=jdbc:mysql://localhost:3306/notebook_manager?createDatabaseIfNotExist=true\\&useSSL=false\\&allowPublicKeyRetrieval=true -Dspring.datasource.username=root -Dspring.datasource.password=root123 -Dspring.jpa.hibernate.ddl-auto=none -jar /api/notebookmanager.jar"]
