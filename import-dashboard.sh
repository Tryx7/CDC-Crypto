#!/bin/bash

# Wait for Grafana to be ready
echo "Waiting for Grafana to be ready..."
until curl -s http://localhost:3000/api/health | grep -q "ok"; do
    sleep 2
done

echo "Grafana is ready. Importing dashboard..."

# Create dashboard via API
curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d '{
  "dashboard": {
    "title": "Cryptocurrency Real-Time Analytics",
    "tags": ["crypto", "binance", "real-time"],
    "timezone": "browser",
    "refresh": "5s",
    "panels": [
      {
        "id": 1,
        "title": "Top 5 Gainers (24h)",
        "type": "table",
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 0},
        "targets": [
          {
            "refId": "A",
            "datasource": "PostgreSQL",
            "rawSql": "SELECT symbol, ROUND(price_change_percent::numeric, 2) as percent_change, ROUND(last_price::numeric, 2) as current_price, ROUND(volume::numeric, 2) as volume_24h FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent DESC LIMIT 5",
            "format": "table"
          }
        ]
      },
      {
        "id": 2,
        "title": "Top 5 Losers (24h)",
        "type": "table",
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 0},
        "targets": [
          {
            "refId": "A",
            "datasource": "PostgreSQL",
            "rawSql": "SELECT symbol, ROUND(price_change_percent::numeric, 2) as percent_change, ROUND(last_price::numeric, 2) as current_price FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent ASC LIMIT 5",
            "format": "table"
          }
        ]
      },
      {
        "id": 3,
        "title": "BTC Price Trend (24h)",
        "type": "timeseries",
        "gridPos": {"h": 9, "w": 12, "x": 0, "y": 8},
        "targets": [
          {
            "refId": "A",
            "datasource": "PostgreSQL",
            "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as price FROM klines WHERE symbol = '\''BTCUSDT'\'' AND interval = '\''1h'\'' AND timestamp >= NOW() - INTERVAL '\''24 hours'\'' ORDER BY timestamp",
            "format": "time_series"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "custom": {
              "drawStyle": "line",
              "lineWidth": 2,
              "fillOpacity": 10
            }
          }
        }
      },
      {
        "id": 4,
        "title": "ETH Price Trend (24h)",
        "type": "timeseries",
        "gridPos": {"h": 9, "w": 12, "x": 12, "y": 8},
        "targets": [
          {
            "refId": "A",
            "datasource": "PostgreSQL",
            "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as price FROM klines WHERE symbol = '\''ETHUSDT'\'' AND interval = '\''1h'\'' AND timestamp >= NOW() - INTERVAL '\''24 hours'\'' ORDER BY timestamp",
            "format": "time_series"
          }
        ]
      },
      {
        "id": 5,
        "title": "Latest Prices",
        "type": "table",
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 17},
        "targets": [
          {
            "refId": "A",
            "datasource": "PostgreSQL",
            "rawSql": "SELECT DISTINCT ON (symbol) symbol, ROUND(price::numeric, 2) as price, timestamp FROM latest_prices WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY symbol, timestamp DESC",
            "format": "table"
          }
        ]
      },
      {
        "id": 6,
        "title": "Trading Volume (24h)",
        "type": "bargauge",
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 17},
        "targets": [
          {
            "refId": "A",
            "datasource": "PostgreSQL",
            "rawSql": "SELECT symbol, ROUND(volume::numeric, 0) as volume FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY volume DESC LIMIT 10",
            "format": "table"
          }
        ]
      }
    ]
  },
  "overwrite": true
}'

echo ""
echo "Dashboard imported successfully!"
echo "Access it at: http://localhost:3000"
