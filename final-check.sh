#!/bin/bash

echo "========================================="
echo "  CRYPTO PIPELINE - FINAL STATUS CHECK"
echo "========================================="
echo ""

echo "1. Services Status:"
docker compose ps --format "table {{.Service}}\t{{.Status}}" | head -10
echo ""

echo "2. PostgreSQL Data:"
docker exec crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
SELECT 
  'latest_prices' as table_name, COUNT(*) as rows FROM latest_prices
UNION ALL
SELECT 'ticker_24h', COUNT(*) FROM ticker_24h
UNION ALL
SELECT 'order_book', COUNT(*) FROM order_book
UNION ALL
SELECT 'recent_trades', COUNT(*) FROM recent_trades
UNION ALL
SELECT 'klines', COUNT(*) FROM klines;
"
echo ""

echo "3. Kafka Topics:"
docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list | grep crypto | wc -l
echo " crypto topics found"
echo ""

echo "4. Connectors Status:"
curl -s http://localhost:8083/connectors | jq -r '.[]' | wc -l
echo " connectors registered"
echo ""

echo "5. Grafana Status:"
echo "   - Datasources: $(curl -s http://admin:admin123@localhost:3000/api/datasources | jq length)"
echo "   - Dashboards: $(curl -s http://admin:admin123@localhost:3000/api/search | jq length)"
echo ""

echo "========================================="
echo "  ACCESS POINTS"
echo "========================================="
echo "  Grafana:    http://localhost:3000"
echo "  Kafka UI:   http://localhost:8080"
echo "  PostgreSQL: localhost:5433"
echo ""
echo "  Login: admin / admin123"
echo "========================================="
