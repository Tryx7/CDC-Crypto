#!/bin/bash

echo "====================================="
echo "Crypto Pipeline Health Check"
echo "====================================="
echo ""

# Check services
echo "1. Service Status:"
docker compose ps --format "table {{.Service}}\t{{.Status}}"
echo ""

# Check connectors
echo "2. Kafka Connectors:"
curl -s http://localhost:8083/connectors | jq -r '.[]' | while read connector; do
    status=$(curl -s http://localhost:8083/connectors/$connector/status | jq -r '.connector.state')
    echo "  - $connector: $status"
done
echo ""

# Check PostgreSQL data
echo "3. PostgreSQL Row Counts:"
docker exec -t crypto_postgres psql -U crypto_admin -d crypto_pipeline -t -c "
    SELECT 'latest_prices: ' || COUNT(*) FROM latest_prices
    UNION ALL
    SELECT 'ticker_24h: ' || COUNT(*) FROM ticker_24h
    UNION ALL
    SELECT 'order_book: ' || COUNT(*) FROM order_book
    UNION ALL
    SELECT 'recent_trades: ' || COUNT(*) FROM recent_trades
    UNION ALL
    SELECT 'klines: ' || COUNT(*) FROM klines;
" | grep -v "^$"
echo ""

# Check Kafka topics
echo "4. Kafka Topics:"
docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list | grep crypto
echo ""

echo "5. Access Points:"
echo "  - Grafana: http://localhost:3000 (admin/admin123)"
echo "  - Kafka UI: http://localhost:8080"
echo "  - PostgreSQL: localhost:5433"
echo ""

echo "====================================="
