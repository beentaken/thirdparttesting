# Everything happens inside Docker: certs + cassandra.yaml are generated at build time.
# DEV ONLY: the private key is baked into the image.

# Stage 1: generate certs with keytool from the Cassandra image
FROM cassandra:5.0 AS certs
RUN mkdir /certs && cd /certs && \
    keytool -genkeypair -alias node1 -keyalg RSA -keysize 2048 -validity 365 \
      -keystore keystore.p12 -storetype PKCS12 -storepass changeit \
      -dname "CN=cassandra, OU=dev, O=example, C=SG" \
      -ext "SAN=dns:cassandra,dns:localhost,ip:127.0.0.1" && \
    keytool -exportcert -rfc -alias node1 -keystore keystore.p12 -storepass changeit -file node1.pem && \
    keytool -importcert -alias node1 -file node1.pem -keystore truststore.p12 \
      -storetype PKCS12 -storepass changeit -noprompt && \
    chmod -R a+rX /certs

# Stage 2: patch the stock cassandra.yaml with the TLS settings
FROM python:3-alpine AS patch
WORKDIR /w
RUN pip install --no-cache-dir pyyaml
COPY --from=certs /etc/cassandra/cassandra.yaml cassandra.default.yaml
COPY patch-yaml.py .
RUN python patch-yaml.py

# Final image
FROM cassandra:5.0
COPY --from=certs /certs /etc/cassandra/certs
COPY --from=patch /w/cassandra.yaml /etc/cassandra/cassandra.yaml
