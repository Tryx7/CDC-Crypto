#!/bin/bash

echo "Creating Cryptocurrency Dashboard..."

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
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT symbol, ROUND(price_change_percent::numeric, 2) as \"% Change\", ROUND(last_price::numeric, 2) as \"Price (USDT)\", ROUND(volume::numeric, 0) as \"Volume\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent DESC LIMIT 5",
            "format": "table"
          }
        ]
      },
      {
        "id": 2,
        "title": "Top 5 Losers (24h)",
        "type": "table",
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 0},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT symbol, ROUND(price_change_percent::numeric, 2) as \"% Change\", ROUND(last_price::numeric, 2) as \"Price (USDT)\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent ASC LIMIT 5",
            "format": "table"
          }
        ]
      },
      {
        "id": 3,
        "title": "BTC Price Trend (24h)",
        "type": "timeseries",
        "gridPos": {"h": 9, "w": 12, "x": 0, "y": 8},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as value FROM klines WHERE symbol = '\''BTCUSDT'\'' AND interval = '\''1h'\'' AND timestamp >= NOW() - INTERVAL '\''24 hours'\'' ORDER BY timestamp",
            "format": "time_series"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "custom": {
              "drawStyle": "line",
              "lineWidth": 2,
              "fillOpacity": 10,
              "showPoints": "never"
            },
            "color": {
              "mode": "palette-classic"
            },
            "unit": "currencyUSD"
          }
        }
      },
      {
        "id": 4,
        "title": "ETH Price Trend (24h)",
        "type": "timeseries",
        "gridPos": {"h": 9, "w": 12, "x": 12, "y": 8},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as value FROM klines WHERE symbol = '\''ETHUSDT'\'' AND interval = '\''1h'\'' AND timestamp >= NOW() - INTERVAL '\''24 hours'\'' ORDER BY timestamp",
            "format": "time_series"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "custom": {
              "drawStyle": "line",
              "lineWidth": 2,
              "fillOpacity": 10
            },
            "unit": "currencyUSD"
          }
        }
      },
      {
        "id": 5,
        "title": "Current Prices (All Symbols)",
        "type": "table",
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 17},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT DISTINCT ON (symbol) symbol, ROUND(price::numeric, 2) as \"Price (USDT)\", timestamp as \"Updated\" FROM latest_prices WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY symbol, timestamp DESC",
            "format": "table"
          }
        ]
      },
      {
        "id": 6,
        "title": "24h Trading Volume",
        "type": "bargauge",
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 17},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT symbol as metric, ROUND(volume::numeric, 0) as value FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY volume DESC LIMIT 10",
            "format": "table"
          }
        ],
        "options": {
          "orientation": "horizontal",
          "displayMode": "gradient"
        }
      },
      {
        "id": 7,
        "title": "Recent Trades Count (Last 5 min)",
        "type": "stat",
        "gridPos": {"h": 4, "w": 8, "x": 0, "y": 25},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT COUNT(*) as value FROM recent_trades WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\''",
            "format": "table"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "color": {
              "mode": "thresholds"
            },
            "thresholds": {
              "mode": "absolute",
              "steps": [
                {"color": "green", "value": null},
                {"color": "yellow", "value": 100},
                {"color": "red", "value": 500}
              ]
            }
          }
        }
      },
      {
        "id": 8,
        "title": "Data Points in PostgreSQL",
        "type": "stat",
        "gridPos": {"h": 4, "w": 8, "x": 8, "y": 25},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT SUM(cnt) as value FROM (SELECT COUNT(*) as cnt FROM latest_prices UNION ALL SELECT COUNT(*) FROM ticker_24h UNION ALL SELECT COUNT(*) FROM klines) t",
            "format": "table"
          }
        ]
      },
      {
        "id": 9,
        "title": "Pipeline Status",
        "type": "stat",
        "gridPos": {"h": 4, "w": 8, "x": 16, "y": 25},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "datasource": {
              "type": "grafana-postgresql-datasource",
              "uid": "postgres-ds"
            },
            "rawSql": "SELECT CASE WHEN MAX(timestamp) >= NOW() - INTERVAL '\''2 minutes'\'' THEN 1 ELSE 0 END as value FROM latest_prices",
            "format": "table"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "mappings": [
              {"type": "value", "value": "1", "text": "✓ LIVE"},
              {"type": "value", "value": "0", "text": "✗ OFFLINE"}
            ],
            "color": {
              "mode": "thresholds"
            },
            "thresholds": {
              "mode": "absolute",
              "steps": [
                {"color": "red", "value": null},
                {"color": "green", "value": 1}
              ]
            }
          }
        }
      }
    ]
  },
  "overwrite": false
}'

echo ""
echo "Dashboard created!"
echo "Access at: http://localhost:3000"
