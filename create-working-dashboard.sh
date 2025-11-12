#!/bin/bash

echo "Creating working Grafana dashboard..."

curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d '{
  "dashboard": {
    "title": "Crypto Real-Time Dashboard",
    "tags": ["crypto", "live"],
    "timezone": "browser",
    "refresh": "10s",
    "time": {
      "from": "now-1h",
      "to": "now"
    },
    "panels": [
      {
        "id": 1,
        "title": "Top 5 Gainers (24h % Change)",
        "type": "table",
        "gridPos": {"h": 9, "w": 12, "x": 0, "y": 0},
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
            "rawSql": "SELECT symbol as \"Symbol\", ROUND(price_change_percent::numeric, 2) as \"% Change\", ROUND(last_price::numeric, 2) as \"Price (USDT)\", ROUND(volume::numeric, 0) as \"Volume\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent DESC LIMIT 5",
            "format": "table"
          }
        ],
        "transformations": [],
        "options": {
          "showHeader": true
        }
      },
      {
        "id": 2,
        "title": "Top 5 Losers (24h % Change)",
        "type": "table",
        "gridPos": {"h": 9, "w": 12, "x": 12, "y": 0},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT symbol as \"Symbol\", ROUND(price_change_percent::numeric, 2) as \"% Change\", ROUND(last_price::numeric, 2) as \"Price (USDT)\" FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY price_change_percent ASC LIMIT 5",
            "format": "table"
          }
        ]
      },
      {
        "id": 3,
        "title": "Current Prices (All Symbols)",
        "type": "table",
        "gridPos": {"h": 9, "w": 12, "x": 0, "y": 9},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT DISTINCT ON (symbol) symbol as \"Symbol\", ROUND(price::numeric, 2) as \"Price (USDT)\", TO_CHAR(timestamp, '\''HH24:MI:SS'\'') as \"Time\" FROM latest_prices WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY symbol, timestamp DESC",
            "format": "table"
          }
        ]
      },
      {
        "id": 4,
        "title": "24h Trading Volume",
        "type": "bargauge",
        "gridPos": {"h": 9, "w": 12, "x": 12, "y": 9},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT symbol as metric, ROUND(volume::numeric, 0) as value FROM ticker_24h WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\'' ORDER BY volume DESC LIMIT 10",
            "format": "table"
          }
        ],
        "options": {
          "orientation": "horizontal",
          "displayMode": "gradient",
          "showUnfilled": true
        },
        "fieldConfig": {
          "defaults": {
            "color": {
              "mode": "palette-classic"
            }
          }
        }
      },
      {
        "id": 5,
        "title": "BTC Price Trend (1h candles)",
        "type": "timeseries",
        "gridPos": {"h": 10, "w": 12, "x": 0, "y": 18},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as \"BTC Price\" FROM klines WHERE symbol = '\''BTCUSDT'\'' AND interval = '\''1h'\'' ORDER BY timestamp",
            "format": "time_series"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "custom": {
              "drawStyle": "line",
              "lineWidth": 2,
              "fillOpacity": 20,
              "gradientMode": "opacity",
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
        "id": 6,
        "title": "ETH Price Trend (1h candles)",
        "type": "timeseries",
        "gridPos": {"h": 10, "w": 12, "x": 12, "y": 18},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT timestamp as time, ROUND(close_price::numeric, 2) as \"ETH Price\" FROM klines WHERE symbol = '\''ETHUSDT'\'' AND interval = '\''1h'\'' ORDER BY timestamp",
            "format": "time_series"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "custom": {
              "drawStyle": "line",
              "lineWidth": 2,
              "fillOpacity": 20
            },
            "unit": "currencyUSD"
          }
        }
      },
      {
        "id": 7,
        "title": "Pipeline Status",
        "type": "stat",
        "gridPos": {"h": 4, "w": 8, "x": 0, "y": 28},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT CASE WHEN EXTRACT(EPOCH FROM (NOW() - MAX(timestamp))) < 120 THEN 1 ELSE 0 END as value FROM latest_prices",
            "format": "table"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "mappings": [
              {"type": "value", "value": "1", "text": "✓ LIVE"},
              {"type": "value", "value": "0", "text": "✗ STALE"}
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
        },
        "options": {
          "graphMode": "none",
          "textMode": "value"
        }
      },
      {
        "id": 8,
        "title": "Total Data Points",
        "type": "stat",
        "gridPos": {"h": 4, "w": 8, "x": 8, "y": 28},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT (SELECT COUNT(*) FROM latest_prices) + (SELECT COUNT(*) FROM ticker_24h) + (SELECT COUNT(*) FROM klines) as value",
            "format": "table"
          }
        ],
        "options": {
          "graphMode": "area",
          "textMode": "value_and_name"
        }
      },
      {
        "id": 9,
        "title": "Recent Trades (5 min)",
        "type": "stat",
        "gridPos": {"h": 4, "w": 8, "x": 16, "y": 28},
        "datasource": {
          "type": "grafana-postgresql-datasource",
          "uid": "postgres-ds"
        },
        "targets": [
          {
            "refId": "A",
            "rawSql": "SELECT COUNT(*) as value FROM recent_trades WHERE timestamp >= NOW() - INTERVAL '\''5 minutes'\''",
            "format": "table"
          }
        ]
      }
    ]
  },
  "overwrite": false
}'

echo ""
echo "Dashboard created successfully!"
echo ""
echo "Access at: http://localhost:3000"
echo "Navigate to: Dashboards > Crypto Real-Time Dashboard"
