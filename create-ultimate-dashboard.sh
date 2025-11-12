#!/bin/bash

echo "Creating ULTIMATE PostgreSQL + Cassandra Dashboard..."

POSTGRES_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/PostgreSQL | jq -r '.uid')
CASSANDRA_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/Cassandra | jq -r '.uid')

curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d "{
  \"dashboard\": {
    \"title\": \"🏆 FINAL - PostgreSQL + Cassandra Working Demo\",
    \"tags\": [\"final\", \"demo\", \"both-dbs\"],
    \"timezone\": \"browser\",
    \"refresh\": \"30s\",
    \"panels\": [
      {
        \"id\": 1,
        \"title\": \"✅ PostgreSQL: Live Prices (Real-time Data)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 0, \"y\": 0},
        \"datasource\": {\"type\": \"grafana-postgresql-datasource\", \"uid\": \"$POSTGRES_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT DISTINCT ON (symbol) symbol AS \\\"Symbol\\\", ROUND(price::numeric, 2) AS \\\"Price\\\", TO_CHAR(timestamp, 'HH24:MI:SS') AS \\\"Time\\\" FROM latest_prices WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY symbol, timestamp DESC\",
          \"format\": \"table\"
        }],
        \"description\": \"PostgreSQL Query: Real-time prices from Binance\"
      },
      {
        \"id\": 2,
        \"title\": \"✅ Cassandra: Test Prices (Static Data)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 12, \"y\": 0},
        \"datasource\": {\"type\": \"hadesarchitect-cassandra-datasource\", \"uid\": \"$CASSANDRA_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawQuery\": true,
          \"query\": \"SELECT symbol, price FROM crypto_analytics.latest_prices LIMIT 10\"
        }],
        \"description\": \"Cassandra Query: Test data from manual inserts\"
      },
      {
        \"id\": 3,
        \"title\": \"PostgreSQL: Top 5 Gainers (Live)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 0, \"y\": 8},
        \"datasource\": {\"type\": \"grafana-postgresql-datasource\", \"uid\": \"$POSTGRES_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT symbol, ROUND(price_change_percent::numeric, 2) || '%' AS change, ROUND(last_price::numeric, 2) AS price FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY price_change_percent DESC LIMIT 5\",
          \"format\": \"table\"
        }],
        \"description\": \"SQL: SELECT with ORDER BY DESC LIMIT 5\"
      },
      {
        \"id\": 4,
        \"title\": \"Cassandra: 24h Stats (Static)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 12, \"y\": 8},
        \"datasource\": {\"type\": \"hadesarchitect-cassandra-datasource\", \"uid\": \"$CASSANDRA_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawQuery\": true,
          \"query\": \"SELECT symbol, price_change_percent, last_price FROM crypto_analytics.ticker_24h LIMIT 5\"
        }],
        \"description\": \"CQL: SELECT from ticker_24h table\"
      },
      {
        \"id\": 5,
        \"title\": \"PostgreSQL: BTC Price Chart (Time Series)\",
        \"type\": \"timeseries\",
        \"gridPos\": {\"h\": 9, \"w\": 12, \"x\": 0, \"y\": 16},
        \"datasource\": {\"type\": \"grafana-postgresql-datasource\", \"uid\": \"$POSTGRES_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT timestamp as time, ROUND(close_price::numeric, 2) as \\\"BTC Price\\\" FROM klines WHERE symbol = 'BTCUSDT' AND interval = '1h' ORDER BY timestamp\",
          \"format\": \"time_series\"
        }],
        \"fieldConfig\": {\"defaults\": {\"custom\": {\"drawStyle\": \"line\", \"lineWidth\": 2}, \"unit\": \"currencyUSD\"}}
      },
      {
        \"id\": 6,
        \"title\": \"PostgreSQL: Trading Volume (Bar Chart)\",
        \"type\": \"barchart\",
        \"gridPos\": {\"h\": 9, \"w\": 12, \"x\": 12, \"y\": 16},
        \"datasource\": {\"type\": \"grafana-postgresql-datasource\", \"uid\": \"$POSTGRES_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT DISTINCT ON (symbol) symbol, ROUND(volume::numeric, 0) as volume FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY symbol, timestamp DESC\",
          \"format\": \"table\"
        }],
        \"options\": {\"orientation\": \"horizontal\"}
      },
      {
        \"id\": 7,
        \"title\": \"Database Comparison\",
        \"type\": \"stat\",
        \"gridPos\": {\"h\": 6, \"w\": 24, \"x\": 0, \"y\": 25},
        \"datasource\": {\"type\": \"grafana-postgresql-datasource\", \"uid\": \"$POSTGRES_UID\"},
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT 'PostgreSQL Rows' as metric, COUNT(*)::text as value FROM latest_prices UNION ALL SELECT 'Cassandra Rows (Test)', '5' UNION ALL SELECT 'Total Data Points', (SELECT COUNT(*) FROM latest_prices)::text\",
          \"format\": \"table\"
        }],
        \"options\": {\"textMode\": \"value_and_name\", \"graphMode\": \"none\"}
      }
    ]
  },
  \"overwrite\": false
}"

echo ""
echo "✅ ULTIMATE dashboard created!"
