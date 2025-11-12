# Quick Start Guide - CH02-2025 Crypto Pipeline

Get your real-time cryptocurrency data pipeline running in under 10 minutes!

## Prerequisites Check

```bash
# Check Docker
docker --version
# Should show: Docker version 20.10+ or higher

# Check Docker Compose
docker compose version
# Should show: Docker Compose version 2.0+ or higher

# Check available resources
docker info | grep -E "CPUs|Total Memory"
# Should have: 2+ CPUs, 8GB+ RAM
```

## 1. Setup Project Structure (2 minutes)

```bash
# Create project directory
mkdir -p crypto-pipeline && cd crypto-pipeline

# Create required subdirectories
mkdir -p crypto-fetcher \
         grafana/provisioning/datasources \
         grafana/dashboards \
         connectors

# Create all required files (copy from artifacts)
# - docker-compose.yml
# - .env
# - init-db.sql
# - cassandra-init.cql
# - debezium-postgres-connector.json
# - setup-connectors.sh
# - monitor.sh
# - utils.sh
# - crypto-fetcher/Dockerfile
# - crypto-fetcher/requirements.txt
# - crypto-fetcher/main.py
# - grafana/provisioning/datasources/datasources.yml
# - grafana/dashboards/crypto-dashboard.json

# Make scripts executable
chmod +x setup-connectors.sh monitor.sh utils.sh
```

## 2. Configure Environment (1 minute)

Edit the `.env` file and update passwords:

```bash
# Edit .env file
nano .env

# Change these values:
POSTGRES_PASSWORD=YourStrongPassword123!
GRAFANA_ADMIN_PASSWORD=YourGrafanaPassword123!
```

## 3. Start Services (3 minutes)

```bash
# Start all services
docker compose up -d

# Wait for services to initialize (about 2 minutes)
# Watch the logs
docker compose logs -f

# Press Ctrl+C when you see services starting successfully
```

## 4. Initialize Cassandra (1 minute)

```bash
# Wait for Cassandra to be fully ready
sleep 60

# Initialize Cassandra schema
docker exec -it crypto_cassandra cqlsh -f /docker-entrypoint-initdb.d/cassandra-init.cql

# Verify keyspace created
docker exec -it crypto_cassandra cqlsh -e "DESCRIBE KEYSPACE crypto_analytics;"
```

## 5. Setup CDC Connectors (2 minutes)

```bash
# Wait for Kafka Connect to be ready
sleep 30

# Register all connectors
./setup-connectors.sh

# Verify connectors
curl -s http://localhost:8083/connectors | jq
```

## 6. Verify Data Flow (1 minute)

```bash
# Run health check
./monitor.sh

# Or use the utility menu
./utils.sh
# Select option 16 for health check
```

## Expected Results

After 10 minutes, you should see:

✅ All 8 services running
✅ Data flowing from Binance API
✅ PostgreSQL tables populated
✅ Kafka topics created and receiving messages
✅ Cassandra tables receiving replicated data
✅ Grafana dashboards showing real-time metrics

## Access Your Services

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://localhost:3000 | admin / admin123 |
| **Kafka UI** | http://localhost:8080 | No auth |
| **Kafka Connect** | http://localhost:8083 | No auth |

## Quick Commands

```bash
# View all logs
docker compose logs -f

# View specific service logs
docker compose logs -f crypto-fetcher

# Check service status
docker compose ps

# Restart a service
docker compose restart crypto-fetcher

# Stop all services
docker compose down

# Start all services
docker compose up -d
```

## Verify Data Pipeline

### Check PostgreSQL Data
```bash
docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline

# In psql shell:
SELECT COUNT(*) FROM latest_prices;
SELECT symbol, price FROM latest_prices ORDER BY timestamp DESC LIMIT 10;
\q
```

### Check Kafka Topics
```bash
# List topics
docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list

# View messages from a topic
docker exec crypto_kafka kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic crypto.public.latest_prices \
  --from-beginning \
  --max-messages 5
```

### Check Cassandra Data
```bash
docker exec -it crypto_cassandra cqlsh

# In cqlsh shell:
USE crypto_analytics;
SELECT COUNT(*) FROM latest_prices;
SELECT * FROM latest_prices LIMIT 5;
exit
```

### Check Grafana Dashboard

1. Open http://localhost:3000
2. Login with admin / admin123
3. Navigate to Dashboards
4. Open "Cryptocurrency Real-Time Analytics"
5. Verify all panels showing data

## Troubleshooting

### Services won't start
```bash
# Check logs for errors
docker compose logs

# Restart all services
docker compose down && docker compose up -d
```

### No data in PostgreSQL
```bash
# Check fetcher logs
docker compose logs crypto-fetcher

# Restart fetcher
docker compose restart crypto-fetcher
```

### Connectors not working
```bash
# Check connector status
curl http://localhost:8083/connectors/crypto-postgres-connector/status | jq

# Reset connectors
./setup-connectors.sh
```

### Kafka topics empty
```bash
# Check if Debezium connector is running
curl http://localhost:8083/connectors/crypto-postgres-connector/status | jq

# Check PostgreSQL has data
docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "SELECT COUNT(*) FROM latest_prices;"
```

## Next Steps

Once your pipeline is running:

1. **Customize Dashboard**: Add more panels in Grafana
2. **Add Symbols**: Edit `main.py` to track more cryptocurrencies
3. **Adjust Intervals**: Change `FETCH_INTERVAL` in `.env`
4. **Setup Alerts**: Configure Grafana alerts for price changes
5. **Optimize Performance**: Tune PostgreSQL and Cassandra settings

## Useful Scripts

```bash
# Interactive utility menu
./utils.sh

# Health monitoring
./monitor.sh

# View connector status
curl http://localhost:8083/connectors | jq

# View Kafka topics
docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list
```

## Getting Help

If you encounter issues:

1. Run `./monitor.sh` for health check
2. Check logs: `docker compose logs [service-name]`
3. Verify all services running: `docker compose ps`
4. Review the full README.md for detailed documentation

## Success Indicators

Your pipeline is working correctly when:

- ✅ `./monitor.sh` shows all green checkmarks
- ✅ Grafana dashboard updates every 5 seconds
- ✅ Kafka UI shows messages in all `crypto.public.*` topics
- ✅ PostgreSQL tables have rows with recent timestamps
- ✅ Cassandra tables have matching data
- ✅ No error messages in `docker compose logs`

## Resource Usage

Expected resource consumption:

- **CPU**: 20-40% on 4-core system
- **RAM**: 4-6GB total
- **Disk**: ~5GB for initial setup
- **Network**: ~1-5 Mbps (Binance API calls)

## Production Considerations

Before deploying to production:

1. Change all default passwords in `.env`
2. Enable SSL/TLS for all services
3. Implement proper secrets management
4. Setup automated backups
5. Configure monitoring and alerting
6. Restrict network access
7. Review and optimize resource limits

---

**Time to Deploy**: ~10 minutes
**Skill Level**: Intermediate
**Support**: Check README.md and DEPLOYMENT_CHECKLIST.md