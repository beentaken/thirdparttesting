# Solace PubSub+ HTTP + HTTPS Docker Compose (local lab)

## Contents
- `docker-compose.yml`: Solace Standard broker with HTTP and TLS service ports published.
- `generate-cert.sh`: creates a self-signed localhost certificate.
- `certs/`: certificate output directory (generated locally).
- `data/`: broker persistent data directory (created on startup).

## Start on Ubuntu

1. Install Docker Engine and the Docker Compose plugin.
2. Generate the certificate:

   ```bash
   ./generate-cert.sh
   ```

3. Set a stronger admin password (recommended):

   ```bash
   export SOLACE_ADMIN_PASSWORD='Use-A-Strong-Password'
   ```

4. Start the broker:

   ```bash
   docker compose up -d
   docker logs -f solace-broker
   ```

The first startup can take a few minutes. The Standard broker requires sufficient memory and shared memory; this compose file allocates 2 GiB shared memory.

## Endpoints

| Service | URL / address |
|---|---|
| Manager HTTP | http://localhost:8080 |
| Manager HTTPS | https://localhost:1943 |
| SMF | localhost:55554 |
| SMF TLS | localhost:55443 |
| MQTT | localhost:1883 |
| MQTT TLS | localhost:8883 |
| AMQP | localhost:5672 |
| AMQP TLS | localhost:5671 |
| Web transport | localhost:8008 |
| Web transport TLS | localhost:1443 |
| MQTT WebSocket | localhost:8000 |
| MQTT WebSocket TLS | localhost:8443 |
| REST | http://localhost:9000 |
| REST TLS | https://localhost:9443 |
| CLI SSH | localhost:2222 |

Log in to PubSub+ Manager with username `admin` and the password set in `SOLACE_ADMIN_PASSWORD` (or the compose default if you did not set it).

## Test HTTPS

```bash
curl -k https://localhost:1943
```

The `-k` option skips verification because this lab uses a self-signed certificate. Your browser will also show a certificate warning until you trust the certificate.

## Important notes

- Publishing a TLS port is not enough by itself; the broker must have a server certificate configured. This compose file mounts `certs/server.pem` and supplies the documented `tls_servercertificate_filepath` bootstrap configuration key.
- Solace bootstrap configuration keys are applied when the broker instance is initialized. If you already have persistent broker data from an earlier run, changing this environment variable may not reconfigure the existing broker. Configure/update the certificate through the Solace CLI or recreate the lab data if you are comfortable losing it.
- This is a local learning setup, not a production deployment. Do not expose it directly to the internet. Change the sample password.
- The generated certificate is for `localhost` and `127.0.0.1` only. If connecting from another machine, generate a certificate with that machine's DNS name/IP in the Subject Alternative Name.
- HTTP/plaintext and HTTPS/TLS are separate listeners. Enabling HTTPS management does not automatically force all clients to use TLS.

## Stop

```bash
docker compose down
```

To remove the broker's persisted local data as well (destructive):

```bash
docker compose down
sudo rm -rf ./data
```

Official references:
- https://docs.solace.com/Software-Broker/SW-Broker-Set-Up/Containers/Deploying-Container-in-Production.htm
- https://docs.solace.com/Software-Broker/Container-Tasks/Config-Secrets.htm
- https://github.com/SolaceLabs/solace-single-docker-compose
