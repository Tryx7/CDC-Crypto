#!/bin/bash

echo "Creating comprehensive dual-database dashboard..."

# Get datasource UIDs
POSTGRES_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/PostgreSQL | jq -r '.uid')
CASSANDRA_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/Cassandra | jq -r '.uid')

echo "PostgreSQL UID: $POSTGRES_UID"
echo "Cassandra UID: $CASSANDRA_UID"

curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d "{
  \"dashboard\": {
    \"title\": \"Crypto Analytics - PostgreSQL & Cassandra\",
    \"tags\": [\"crypto\", \"dual-db\", \"demo\"],
    \"timezone\": \"browser\",
    \"refresh\": \"30s\",
    \"panels\": [
      {
        \"id\": 1,
        \"title\": \"PostgreSQL - Top 5 Gainers (Real-time)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 0, \"y\": 0},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT symbol as \\\"Symbol\\\", ROUND(price_change_percent::numeric, 2) as \\\"% Change\\\", ROUND(last_price::numeric, 2) as \\\"Price (USD)\\\", ROUND(volume::numeric, 0) as \\\"Volume\\\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY price_change_percent DESC LIMIT 5\",
          \"format\": \"table\"
        }]
      },
      {
        \"id\": 2,
        \"title\": \"Cassandra - Latest Prices (Test Data)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 12, \"y\": 0},
        \"datasource\": {
          \"type\": \"hadesarchitect-cassandra-datasource\",
          \"uid\": \"$CASSANDRA_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawQuery\": true,
          \"query\": \"SELECT symbol, timestamp, price FROM crypto_analytics.latest_prices LIMIT 10\"
        }]
      },
      {
        \"id\": 3,
        \"title\": \"PostgreSQL - Current Prices (All Symbols)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 0, \"y\": 8},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT DISTINCT ON (symbol) symbol as \\\"Symbol\\\", ROUND(price::numeric, 2) as \\\"Price (USD)\\\", TO_CHAR(timestamp, 'HH24:MI:SS') as \\\"Last Update\\\" FROM latest_prices WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY symbol, timestamp DESC\",
          \"format\": \"table\"
        }]
      },
      {
        \"id\": 4,
        \"title\": \"Cassandra - 24h Stats (Test Data)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 12, \"y\": 8},
        \"datasource\": {
          \"type\": \"hadesarchitect-cassandra-datasource\",
          \"uid\": \"$CASSANDRA_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawQuery\": true,
          \"query\": \"SELECT symbol, price_change_percent, last_price, volume FROM crypto_analytics.ticker_24h LIMIT 10\"
        }]
      },
      {
        \"id\": 5,
        \"title\": \"PostgreSQL - BTC Price Trend\",
        \"type\": \"timeseries\",
        \"gridPos\": {\"h\": 9, \"w\": 12, \"x\": 0, \"y\": 16},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT timestamp as time, ROUND(close_price::numeric, 2) as \\\"BTC Price\\\" FROM klines WHERE symbol = 'BTCUSDT' AND interval = '1h' ORDER BY timestamp\",
          \"format\": \"time_series\"
        }],
        \"fieldConfig\": {
          \"defaults\": {
            \"custom\": {\"drawStyle\": \"line\", \"lineWidth\": 2, \"fillOpacity\": 20},
            \"unit\": \"currencyUSD\",
            \"color\": {\"fixedColor\": \"orange\"}
          }
        }
      },
      {
        \"id\": 6,
        \"title\": \"PostgreSQL - Recent Trades Count\",
        \"type\": \"stat\",
        \"gridPos\": {\"h\": 9, \"w\": 12, \"x\": 12, \"y\": 16},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT COUNT(*) as value FROM recent_trades WHERE timestamp >= NOW() - INTERVAL '10 minutes'\",
          \"format\": \"table\"
        }],
        \"fieldConfig\": {
          \"defaults\": {
            \"thresholds\": {
              \"steps\": [
                {\"color\": \"green\", \"value\": null},
                {\"color\": \"yellow\", \"value\": 100},
                {\"color\": \"red\", \"value\": 500}
              ]
            }
          }
        },
        \"options\": {\"graphMode\": \"area\"}
      },
      {
        \"id\": 7,
        \"title\": \"PostgreSQL - Data Comparison by Symbol\",
        \"type\": \"barchart\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 0, \"y\": 25},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT DISTINCT ON (symbol) symbol, ROUND(volume::numeric, 0) as volume FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '10 minutes' ORDER BY symbol, timestamp DESC\",
          \"format\": \"table\"
        }],
        \"options\": {\"orientation\": \"horizontal\"}
      },
      {
        \"id\": 8,
        \"title\": \"PostgreSQL vs Cassandra - Row Count\",
        \"type\": \"stat\",
        \"gridPos\": {\"h\": 8, \"w\": 12, \"x\": 12, \"y\": 25},
        \"datasource\": {
          \"type\": \"grafana-postgresql-datasource\",
          \"uid\": \"$POSTGRES_UID\"
        },
        \"targets\": [{
          \"refId\": \"A\",
          \"rawSql\": \"SELECT 'PostgreSQL' as metric, COUNT(*) as value FROM latest_prices\",
          \"format\": \"table\"
        }]
      }
    ]
  },
  \"overwrite\": false
}"

echo ""
echo "✅ Dual-database dashboard created!"
echo ""
echo "Access at: http://localhost:3000"
