#!/bin/bash

echo "========================================="
echo "COMPLETE CASSANDRA DIAGNOSTIC"
echo "========================================="
echo ""

echo "1. Cassandra Service Status:"
docker compose ps cassandra
echo ""

echo "2. Cassandra Logs (last 30 lines):"
docker compose logs cassandra | tail -30
echo ""

echo "3. Test CQL from Cassandra container itself:"
docker exec crypto_cassandra cqlsh -e "
DESCRIBE KEYSPACE crypto_analytics;
" 2>&1 | head -20
echo ""

echo "4. Check if tables have data:"
docker exec crypto_cassandra cqlsh -e "
USE crypto_analytics;
SELECT COUNT(*) FROM latest_prices;
" 2>&1
echo ""

echo "5. Sample data:"
docker exec crypto_cassandra cqlsh -e "
SELECT * FROM crypto_analytics.latest_prices LIMIT 3;
" 2>&1
echo ""

echo "6. Check Cassandra network from Grafana:"
docker exec crypto_grafana ping -c 2 cassandra 2>&1 || echo "Ping failed"
docker exec crypto_grafana nc -zv cassandra 9042 2>&1
echo ""

echo "7. Check Kafka Connect to Cassandra status:"
curl -s http://localhost:8083/connectors/cassandra-sink-latest-prices/status | jq
echo ""

echo "8. Check if Cassandra connector has errors:"
docker compose logs kafka-connect | grep -i "cassandra\|error" | tail -20

echo ""
echo "========================================="
