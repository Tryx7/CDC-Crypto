#!/bin/bash

echo "Creating comprehensive PostgreSQL dashboard..."

curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d '{
  "dashboard": {
    "title": "Crypto Analytics - Complete",
    "tags": ["crypto", "production"],
    "timezone": "browser",
    "refresh": "10s",
    "panels": [
      {
        "id": 1,
        "title": "🔥 Top 5 Gainers (24h)",
        "type": "table",
        "gridPos": {"h": 8, "w": 8, "x": 0, "y": 0},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT symbol as \"Symbol\", ROUND(price_change_percent::numeric, 2) || '\''%'\'' as \"Change\", ROUND(last_price::numeric, 2) as \"Price\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent DESC LIMIT 5",
          "format": "table"
        }],
        "fieldConfig": {
          "overrides": [{
            "matcher": {"id": "byName", "options": "Change"},
            "properties": [{"id": "custom.cellOptions", "value": {"type": "color-text"}}]
          }]
        }
      },
      {
        "id": 2,
        "title": "📉 Top 5 Losers (24h)",
        "type": "table",
        "gridPos": {"h": 8, "w": 8, "x": 8, "y": 0},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT symbol as \"Symbol\", ROUND(price_change_percent::numeric, 2) || '\''%'\'' as \"Change\", ROUND(last_price::numeric, 2) as \"Price\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent ASC LIMIT 5",
          "format": "table"
        }]
      },
      {
        "id": 3,
        "title": "💰 Current Market Prices",
        "type": "table",
        "gridPos": {"h": 8, "w": 8, "x": 16, "y": 0},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT DISTINCT ON (symbol) symbol as \"Symbol\", '\''$'\'' || ROUND(price::numeric, 2) as \"Price\", TO_CHAR(timestamp, '\''HH24:MI:SS'\'') as \"Updated\" FROM latest_prices ORDER BY symbol, timestamp DESC",
          "format": "table"
        }]
      },
      {
        "id": 4,
        "title": "₿ Bitcoin (BTC) Price Chart",
        "type": "timeseries",
        "gridPos": {"h": 10, "w": 12, "x": 0, "y": 8},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as value FROM klines WHERE symbol = '\''BTCUSDT'\'' AND interval = '\''1h'\'' ORDER BY timestamp",
          "format": "time_series"
        }],
        "fieldConfig": {
          "defaults": {
            "custom": {"drawStyle": "line", "lineWidth": 2, "fillOpacity": 20, "gradientMode": "opacity"},
            "color": {"mode": "thresholds", "fixedColor": "orange"},
            "unit": "currencyUSD"
          }
        }
      },
      {
        "id": 5,
        "title": "⟠ Ethereum (ETH) Price Chart",
        "type": "timeseries",
        "gridPos": {"h": 10, "w": 12, "x": 12, "y": 8},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as value FROM klines WHERE symbol = '\''ETHUSDT'\'' AND interval = '\''1h'\'' ORDER BY timestamp",
          "format": "time_series"
        }],
        "fieldConfig": {
          "defaults": {
            "custom": {"drawStyle": "line", "lineWidth": 2, "fillOpacity": 20},
            "color": {"fixedColor": "blue"},
            "unit": "currencyUSD"
          }
        }
      },
      {
        "id": 6,
        "title": "📊 24h Trading Volumes",
        "type": "barchart",
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 18},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT DISTINCT ON (symbol) symbol, ROUND(volume::numeric, 0) as volume FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY symbol, timestamp DESC",
          "format": "table"
        }],
        "options": {"orientation": "horizontal", "xTickLabelRotation": 0}
      },
      {
        "id": 7,
        "title": "📈 Price Changes Distribution",
        "type": "barchart",
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 18},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT DISTINCT ON (symbol) symbol, ROUND(price_change_percent::numeric, 2) as change FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY symbol, timestamp DESC",
          "format": "table"
        }]
      },
      {
        "id": 8,
        "title": "⚡ Pipeline Status",
        "type": "stat",
        "gridPos": {"h": 4, "w": 6, "x": 0, "y": 26},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT CASE WHEN EXTRACT(EPOCH FROM (NOW() - MAX(timestamp))) < 120 THEN 1 ELSE 0 END as value FROM latest_prices",
          "format": "table"
        }],
        "fieldConfig": {
          "defaults": {
            "mappings": [
              {"type": "value", "value": "1", "text": "✓ LIVE"},
              {"type": "value", "value": "0", "text": "✗ OFFLINE"}
            ],
            "thresholds": {"steps": [{"color": "red", "value": null}, {"color": "green", "value": 1}]}
          }
        },
        "options": {"graphMode": "none", "textMode": "value_and_name"}
      },
      {
        "id": 9,
        "title": "📊 Total Data Points",
        "type": "stat",
        "gridPos": {"h": 4, "w": 6, "x": 6, "y": 26},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT (SELECT COUNT(*) FROM latest_prices) + (SELECT COUNT(*) FROM ticker_24h) + (SELECT COUNT(*) FROM klines) + (SELECT COUNT(*) FROM recent_trades) as value",
          "format": "table"
        }],
        "options": {"graphMode": "area"}
      },
      {
        "id": 10,
        "title": "🔄 Recent Trades (5min)",
        "type": "stat",
        "gridPos": {"h": 4, "w": 6, "x": 12, "y": 26},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT COUNT(*) as value FROM recent_trades WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\''",
          "format": "table"
        }]
      },
      {
        "id": 11,
        "title": "⏱️ Data Freshness",
        "type": "stat",
        "gridPos": {"h": 4, "w": 6, "x": 18, "y": 26},
        "datasource": {"type": "grafana-postgresql-datasource", "uid": "postgres-ds"},
        "targets": [{
          "refId": "A",
          "rawSql": "SELECT EXTRACT(EPOCH FROM (NOW() - MAX(timestamp)))::INT as value FROM latest_prices",
          "format": "table"
        }],
        "fieldConfig": {
          "defaults": {
            "unit": "s",
            "thresholds": {"steps": [{"color": "green", "value": null}, {"color": "yellow", "value": 60}, {"color": "red", "value": 120}]}
          }
        },
        "options": {"graphMode": "none", "text": {"valueSize": 50}}
      }
    ]
  },
  "overwrite": false
}'

echo ""
echo "Complete dashboard created!"
echo "Access: http://localhost:3000"

