# CH02-2025 Project 101 – Real-Time Crypto Data Pipeline

A fully containerized real-time cryptocurrency data pipeline that pulls live data from Binance API, stores it in PostgreSQL, replicates to Cassandra via CDC using Debezium, and provides real-time visualization in Grafana.

## Architecture Overview

```
Binance API → Python Fetcher → PostgreSQL → Debezium CDC → Kafka → Cassandra
                                     ↓                        ↓
                                  Grafana                  Kafka UI
```

## Components

- **PostgreSQL**: Primary data storage with WAL-based CDC
- **Apache Cassandra**: Time-series optimized storage for analytics
- **Apache Kafka + Zookeeper**: Message streaming platform
- **Debezium**: Change Data Capture (CDC) connector
- **Kafka Connect**: Integration framework with DataStax Cassandra Sink
- **Kafka UI**: Web-based Kafka monitoring
- **Grafana**: Real-time metrics visualization
- **Python Fetcher**: Binance API data collection service

## Project Structure

```
crypto-pipeline/
├── docker-compose.yml
├── .env
├── init-db.sql
├── cassandra-init.cql
├── debezium-postgres-connector.json
├── setup-connectors.sh
├── crypto-fetcher/
│   ├── Dockerfile
│   ├── requirements.txt
│   └── main.py
└── grafana/
    ├── provisioning/
    │   └── datasources/
    │       └── datasources.yml
    └── dashboards/
        └── crypto-dashboard.json
```

## Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- Minimum 8GB RAM
- 20GB free disk space

## Quick Start

### 1. Create Project Structure

```bash
# Create main directory
mkdir -p crypto-pipeline && cd crypto-pipeline

# Create subdirectories
mkdir -p crypto-fetcher grafana/provisioning/datasources grafana/dashboards connectors

# Copy all configuration files to their respective locations
```

### 2. Configure Environment Variables

Create a `.env` file in the project root with your configuration (see `.env` template provided).

### 3. Deploy the Stack

```bash
# Start all services
docker compose up -d

# Check service status
docker compose ps

# View logs
docker compose logs -f
```

### 4. Initialize Cassandra Schema

```bash
# Wait for Cassandra to be fully ready (may take 2-3 minutes)
docker exec -it crypto_cassandra cqlsh -f /docker-entrypoint-initdb.d/cassandra-init.cql
```

### 5. Setup CDC Connectors

```bash
# Make setup script executable
chmod +x setup-connectors.sh

# Run connector setup (wait 2-3 minutes after services start)
./setup-connectors.sh

# Verify connectors
curl http://localhost:8083/connectors
```

## Service URLs

- **Kafka UI**: http://localhost:8080
- **Grafana**: http://localhost:3000 (admin/admin123)
- **Kafka Connect API**: http://localhost:8083
- **PostgreSQL**: localhost:5432
- **Cassandra**: localhost:9042

## Data Flow

### 1. Data Ingestion
The Python fetcher service collects data from Binance API every 60 seconds (configurable):

- **Latest Prices**: `/api/v3/ticker/price`
- **24h Statistics**: `/api/v3/ticker/24hr`
- **Order Book**: `/api/v3/depth`
- **Recent Trades**: `/api/v3/trades`
- **Candlesticks**: `/api/v3/klines`

### 2. PostgreSQL Storage
Data is stored in structured tables with indexes:

- `latest_prices`: Current price data
- `ticker_24h`: 24-hour statistics
- `order_book`: Bid/ask depth data
- `recent_trades`: Trade history
- `klines`: Candlestick/OHLCV data

### 3. Change Data Capture
Debezium monitors PostgreSQL WAL and streams changes to Kafka topics:

- `crypto.public.latest_prices`
- `crypto.public.ticker_24h`
- `crypto.public.order_book`
- `crypto.public.recent_trades`
- `crypto.public.klines`

### 4. Cassandra Replication
DataStax Kafka Connector consumes Kafka topics and writes to Cassandra tables optimized for time-series queries.

### 5. Visualization
Grafana connects to both PostgreSQL and Cassandra to display:

- Top 5 gainers/losers by 24h %
- Price trends and candlestick charts
- Trading volume analysis
- Order book spreads
- Recent trade counts

## Monitoring

### Kafka UI
Access http://localhost:8080 to:
- View Kafka topics and messages
- Monitor consumer lag
- Inspect connector status
- Debug message flow

### Grafana Dashboards
Access http://localhost:3000 to view:
- Real-time crypto metrics
- Historical price trends
- Trading volume analysis
- Order book depth

## Database Queries

### PostgreSQL Examples

```sql
-- Top 5 gainers in last hour
SELECT symbol, price_change_percent, last_price
FROM ticker_24h
WHERE timestamp >= NOW() - INTERVAL '1 hour'
ORDER BY price_change_percent DESC
LIMIT 5;

-- Recent BTC trades
SELECT trade_id, price, qty, trade_time
FROM recent_trades
WHERE symbol = 'BTCUSDT'
ORDER BY trade_time DESC
LIMIT 100;
```

### Cassandra Examples

```cql
-- Query latest prices
SELECT * FROM crypto_analytics.latest_prices
WHERE symbol = 'BTCUSDT'
LIMIT 100;

-- Get candlestick data
SELECT * FROM crypto_analytics.klines
WHERE symbol = 'ETHUSDT' AND interval = '1h'
LIMIT 24;
```

## Troubleshooting

### Services Not Starting

```bash
# Check logs
docker compose logs [service-name]

# Restart specific service
docker compose restart [service-name]

# Full restart
docker compose down && docker compose up -d
```

### Connector Issues

```bash
# Check connector status
curl http://localhost:8083/connectors/crypto-postgres-connector/status

# Restart connector
curl -X POST http://localhost:8083/connectors/crypto-postgres-connector/restart

# Delete and recreate
curl -X DELETE http://localhost:8083/connectors/crypto-postgres-connector
./setup-connectors.sh
```

### Database Connection Issues

```bash
# Test PostgreSQL connection
docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline

# Test Cassandra connection
docker exec -it crypto_cassandra cqlsh
```

### Data Not Flowing

1. Verify Python fetcher is running: `docker compose logs crypto-fetcher`
2. Check PostgreSQL data: Connect and query tables
3. Verify Kafka topics: Access Kafka UI at http://localhost:8080
4. Check connector status: `curl http://localhost:8083/connectors`
5. Query Cassandra: Verify data replication

## Performance Tuning

### Adjust Fetch Interval
Edit `.env` file:
```bash
FETCH_INTERVAL=30  # Fetch every 30 seconds
```

### Scale Kafka Connect
Edit `docker-compose.yml`:
```yaml
kafka-connect:
  environment:
    CONNECT_MAX_TASKS: 10
```

### Cassandra Performance
Adjust consistency levels in Cassandra sink connectors for better write performance.

## Security Considerations

1. **Change default passwords** in `.env` file before production
2. **Enable SSL/TLS** for production deployments
3. **Restrict network access** using Docker networks
4. **Implement authentication** for Kafka and Cassandra
5. **Use secrets management** instead of plain text passwords

## Maintenance

### Backup PostgreSQL
```bash
docker exec crypto_postgres pg_dump -U crypto_admin crypto_pipeline > backup.sql
```

### Backup Cassandra
```bash
docker exec crypto_cassandra nodetool snapshot crypto_analytics
```

### Clean Old Data
```sql
-- PostgreSQL: Delete data older than 30 days
DELETE FROM klines WHERE timestamp < NOW() - INTERVAL '30 days';
```

## Scaling

### Horizontal Scaling
- Add more Kafka brokers for higher throughput
- Deploy Cassandra cluster with multiple nodes
- Run multiple Python fetcher instances for different symbol sets

### Vertical Scaling
- Increase container resource limits in `docker-compose.yml`
- Adjust PostgreSQL shared_buffers and work_mem
- Tune Cassandra heap size

## License

This project is provided as-is for educational and production use.

## Support

For issues and questions:
1. Check logs: `docker compose logs`
2. Review Kafka UI: http://localhost:8080
3. Verify connector status: `curl http://localhost:8083/connectors`

## Acknowledgments

- Binance API for real-time crypto data
- Debezium for CDC capabilities
- DataStax for Kafka-Cassandra integration
- Grafana for visualization