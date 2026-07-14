FROM ubuntu:22.04

RUN mkdir /api && \
    mkdir /infrastructure && \
    apt update && \
    apt -y upgrade && \
    apt -y install openjdk-17-jdk python3 python3-pip curl && \
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt -y install nodejs && \
    apt -y autoremove && \
    pip3 install requests && \
    npm install -g ganache@7.9.1

COPY ./apis/erc20/erc20-rest-service-0.1.0.jar /api/app.jar
COPY ./apis/erc20/classes/ /api/classes/
COPY ./apis/erc20/init-contract.py /api/init-contract.py

# JaCoCo: the JDK in this image is 17, but the API's own compiled classes are
# Java 8 bytecode (class file major version 52) -- verified against
# restgym/apis/erc20/classes/io/blk/erc20/Controller.class. JaCoCo 0.8.7 can
# instrument/analyze that bytecode fine, so only 0.8.7 is baked here (matches
# restgym's own erc20 entrypoint, which also uses the 0.8.7 agent).
COPY ./infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar /infrastructure/jacoco/
COPY ./infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar /infrastructure/jacoco/

# The agent the JVM loads and the CLI restberus execs to read its dump must be the same
# version. Declaring both here keeps that pairing with the image that knows its bytecode.
ENV JACOCO_AGENT=/infrastructure/jacoco/org.jacoco.agent-0.8.7-runtime.jar \
    JACOCO_CLI=/infrastructure/jacoco/org.jacoco.cli-0.8.7-nodeps.jar

EXPOSE 8080 8545 12345

# Default entrypoint (the chart overrides this via values.yaml services.erc20.command,
# but keep a sane standalone default): start Ganache, wait for it, start the
# JaCoCo-instrumented JVM, then deploy the test contract in the background
# (mirrors restgym's own startup ordering: API up first, then init-contract.py).
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
echo "Starting Ganache..."\n\
ganache --wallet.deterministic --wallet.totalAccounts 10 --wallet.defaultBalance 100 --chain.networkId 1337 --server.host 0.0.0.0 --server.port 8545 &\n\
\n\
echo "Waiting for Ganache to start..."\n\
sleep 20\n\
\n\
echo "Starting ERC20 REST API..."\n\
java -javaagent:$JACOCO_AGENT=includes=*,output=tcpserver,port=12345,address=* -XX:+UseContainerSupport -XX:MaxRAMPercentage=70.0 -Dfile.encoding=UTF-8 -Dserver.port=8080 -DnodeEndpoint=http://localhost:8545 -DfromAddress=0x90F8bf6A479f320ead074411a4B0e7944Ea8c9C1 -jar /api/app.jar &\n\
API_PID=$!\n\
\n\
(sleep 15 && python3 /api/init-contract.py || echo "Warning: test contract deployment failed") &\n\
\n\
wait $API_PID\n\
' > /start.sh && chmod +x /start.sh

CMD ["/bin/bash", "/start.sh"]
