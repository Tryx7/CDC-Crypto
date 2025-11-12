#!/bin/bash

echo "Creating Query Demonstration Dashboard..."

POSTGRES_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/PostgreSQL | jq -r '.uid')
CASSANDRA_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/Cassandra | jq -r '.uid')

curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d "{
  \"dashboard\": {
    \"title\": \"Query Examples - PostgreSQL & Cassandra\",
    \"tags\": [\"demo\", \"queries\", \"examples\"],
    \"timezone\": \"browser\",
    \"refresh\": \"30s\",
    \"panels\": [
      {
        \"id\": 1,
        \"title\": \"PostgreSQL Query 1: Live Prices (Last 10 min)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 8, \"x\": 0, \"y\": 0},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT DISTINCT ON (symbol) symbol AS \\\"Symbol\\\", ROUND(price::numeric, 2) AS \\\"Price\\\", TO_CHAR(timestamp, 'HH24:MI:SS') AS \\\"Time\\\" FROM latest_prices WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY symbol, timestamp DESC\",
          \"format\": \"table\"
        }],
        \"description\": \"Query: SELECT DISTINCT ON (symbol) symbol, price FROM latest_prices\"
      },
      {
        \"id\": 2,
        \"title\": \"PostgreSQL Query 2: Top Gainers\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 8, \"x\": 8, \"y\": 0},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT symbol AS \\\"Symbol\\\", ROUND(price_change_percent::numeric, 2) AS \\\"Change %\\\", ROUND(last_price::numeric, 2) AS \\\"Price\\\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY price_change_percent DESC LIMIT 5\",
          \"format\": \"table\"
        }],
        \"description\": \"Query: SELECT symbol, price_change_percent, last_price FROM ticker_24h ORDER BY price_change_percent DESC\"
      },
      {
        \"id\": 3,
        \"title\": \"Cassandra Query 1: Test Prices\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 8, \"x\": 16, \"y\": 0},
        \"datasource\": {
          \"type\": \"hadesarchitect-cassandra-datasource\",
          \"uid\": \"$CASSANDRA_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawQuery\": true,
          \"query\": \"SELECT symbol, price FROM crypto_analytics.latest_prices LIMIT 10\"
        }],
        \"description\": \"CQL Query: SELECT symbol, price FROM crypto_analytics.latest_prices\"
      },
      {
        \"id\": 4,
        \"title\": \"PostgreSQL Query 3: Trading Volume\",
        \"type\": \"barchart\",
        \"gridPos\": {\"h\": 8, \"w\": 8, \"x\": 0, \"y\": 8},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT DISTINCT ON (symbol) symbol, ROUND(volume::numeric, 0) as volume FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY symbol, timestamp DESC\",
          \"format\": \"table\"
        }],
        \"description\": \"Query: SELECT symbol, volume FROM ticker_24h\"
      },
      {
        \"id\": 5,
        \"title\": \"PostgreSQL Query 4: BTC Price History\",
        \"type\": \"timeseries\",
        \"gridPos\": {\"h\": 8, \"w\": 8, \"x\": 8, \"y\": 8},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT timestamp as time, ROUND(close_price::numeric, 2) as value FROM klines WHERE symbol = 'BTCUSDT' AND interval = '1h' ORDER BY timestamp\",
          \"format\": \"time_series\"
        }],
        \"fieldConfig\": {
          \"defaults\": {
            \"custom\": {\"drawStyle\": \"line\", \"lineWidth\": 2},
            \"unit\": \"currencyUSD\"
          }
        },
        \"description\": \"Query: SELECT timestamp, close_price FROM klines WHERE symbol = 'BTCUSDT'\"
      },
      {
        \"id\": 6,
        \"title\": \"Cassandra Query 2: 24h Stats\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 8, \"x\": 16, \"y\": 8},
        \"datasource\": {
          \"type\": \"hadesarchitect-cassandra-datasource\",
          \"uid\": \"$CASSANDRA_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawQuery\": true,
          \"query\": \"SELECT symbol, price_change_percent, last_price FROM crypto_analytics.ticker_24h LIMIT 10\"
        }],
        \"description\": \"CQL Query: SELECT symbol, price_change_percent FROM crypto_analytics.ticker_24h\"
      },
      {
        \"id\": 7,
        \"title\": \"PostgreSQL Query 5: Trade Count\",
        \"type\": \"stat\",
        \"gridPos\": {\"h\": 6, \"w\": 8, \"x\": 0, \"y\": 16},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT COUNT(*) as value FROM recent_trades WHERE timestamp >= NOW() - INTERVAL '10 minutes'\",
          \"format\": \"table\"
        }],
        \"options\": {\"graphMode\": \"area\"},
        \"description\": \"Query: SELECT COUNT(*) FROM recent_trades\"
      },
      {
        \"id\": 8,
        \"title\": \"PostgreSQL Query 6: Total Rows\",
        \"type\": \"stat\",
        \"gridPos\": {\"h\": 6, \"w\": 8, \"x\": 8, \"y\": 16},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT (SELECT COUNT(*) FROM latest_prices) + (SELECT COUNT(*) FROM ticker_24h) + (SELECT COUNT(*) FROM klines) as value\",
          \"format\": \"table\"
        }],
        \"description\": \"Query: SELECT SUM(count) FROM all tables\"
      },
      {
        \"id\": 9,
        \"title\": \"Database Comparison\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 6, \"w\": 8, \"x\": 16, \"y\": 16},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT 'PostgreSQL' as database, 'latest_prices' as table, COUNT(*) as rows FROM latest_prices UNION ALL SELECT 'PostgreSQL', 'ticker_24h', COUNT(*) FROM ticker_24h\",
          \"format\": \"table\"
        }],
        \"description\": \"Comparison of row counts across databases\"
      }
    ]
  },
  \"overwrite\": false
}"

echo ""
echo "✅ Query demonstration dashboard created!"
