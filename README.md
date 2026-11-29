# Third-Party Testing Infrastructure

This repository contains Docker Compose configurations for setting up various third-party services with SSL/TLS support for testing and development purposes. The infrastructure includes databases, message brokers, storage systems, authentication services, monitoring tools, and more.
## Services Included

### Databases
- **Database** - Main database service (PostgreSQL/MySQL/etc.)
- **MongoDB** - Document database
- **Redis-SSL** - In-memory data structure store with SSL support
- **Elasticsearch** - Search and analytics engine
- **Weaviate** - Semantic search database

### Message Brokers & Streaming
- **RabbitMQ-SSL** - Message broker with SSL support
- **Kafka-SSL** - Distributed streaming platform
- **IBM MQ** - IBM Message Queue
- **Mosquitto** - MQTT broker

### Storage & Cloud Services
- **MinIO-SSL** - S3-compatible object storage
- **GitLab** - Git repository management
- **Cert Manager** - SSL certificate management

### Authentication & Security
- **Keycloak-SSL** - Identity and access management
- **NGINX** - Web server with SSL support

### Monitoring & Observability
- **Grafana-SSL** - Monitoring dashboard
- **Prometheus** - Monitoring system
- **Kibana-Elasticsearch** - Log analysis and visualization

### Integration Tools
- **Node-RED** - Flow-based development tool

## SSL/TLS Support

All services with network-facing components are configured with SSL/TLS support:
- Self-signed certificates for testing purposes
- Automated certificate generation and management
- Secure communication between services

## Getting Started

1. Clone this repository
2. Navigate to the desired service directory
3. Review the docker-compose.yml file
4. Run `docker-compose up -d` to start the service

## Configuration

Each service directory contains:
- `docker-compose.yml` - Docker Compose configuration
- SSL certificate files (in `certs/` directory)
- Environment variable files (`env`)
- Service-specific configurations

## Security Notes

- These configurations are intended for testing and development environments only
- Production deployments require additional security hardening
- SSL certificates are self-signed for testing purposes
- All passwords and credentials are set to default values for demonstration

## Contributing

Contributions are welcome! Please submit pull requests for new services or improvements to existing configurations.

