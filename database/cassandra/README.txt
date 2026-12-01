docker compose up -d --build
Web UI (Kassandra): http://localhost:8501
  New connection profile: host = cassandra, port = 9042, no username/password needed,
  enable SSL and set the certificate path to /certs/node1.pem

cqlsh inside the container (TLS):
  docker exec -it -e SSL_CERTFILE=/etc/cassandra/certs/node1.pem cassandra cqlsh --ssl localhost 9042
Copy the PEM to the host:
  docker cp cassandra:/etc/cassandra/certs/node1.pem .

Regenerate certs: docker compose down ; docker volume rm cassandra_cassandra_certs ; docker compose build --no-cache ; docker compose up -d
(volume name = <project folder>_cassandra_certs; check with: docker volume ls)



Step 2: Open http://localhost:8501 and create a new connection profile

Use these values:

Host: cassandra. Don't use localhost, because from inside the Kassandra container that points at itself. The Docker Hub page says that for a sibling container on the same network you should use its container name. 
docker
Port: 9042
Username and password: leave blank, because authentication is off in your config.
Datacenter: if there is a field for it, leave it blank or use datacenter1, which is the default with your snitch.
SSL: off for the first test.