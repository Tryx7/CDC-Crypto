#!/bin/bash

echo "========================================="
echo "GRAFANA DATA DIAGNOSIS"
echo "========================================="
echo ""

echo "1. Check PostgreSQL has recent data:"
docker exec crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
SELECT 
  'ticker_24h' as table_name,
  COUNT(*) as total_rows,
  MAX(timestamp) as newest_data,
  NOW() as current_time,
  NOW() - MAX(timestamp) as data_age
FROM ticker_24h;
"

echo ""
echo "2. Sample data from ticker_24h:"
docker exec crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
SELECT 
  symbol,
  ROUND(price_change_percent::numeric, 2) as pct_change,
  ROUND(last_price::numeric, 2) as price,
  timestamp
FROM ticker_24h 
ORDER BY timestamp DESC 
LIMIT 5;
"

echo ""
echo "3. Check if fetcher is running:"
docker compose logs --tail=5 crypto-fetcher | grep -i "completed\|error"

echo ""
echo "4. Test exact Grafana query (5 min window):"
docker exec crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
SELECT 
  symbol,
  ROUND(price_change_percent::numeric, 2) as percent_change,
  ROUND(last_price::numeric, 2) as current_price
FROM ticker_24h 
WHERE timestamp >= NOW() - INTERVAL '5 minutes' 
ORDER BY price_change_percent DESC 
LIMIT 5;
"

echo ""
echo "5. Test with 1 hour window:"
docker exec crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
SELECT 
  symbol,
  ROUND(price_change_percent::numeric, 2) as percent_change,
  ROUND(last_price::numeric, 2) as current_price
FROM ticker_24h 
WHERE timestamp >= NOW() - INTERVAL '1 hour' 
ORDER BY price_change_percent DESC 
LIMIT 5;
"

echo ""
echo "6. Check Cassandra data:"
docker exec crypto_cassandra cqlsh -e "
SELECT symbol, timestamp, price 
FROM crypto_analytics.latest_prices 
LIMIT 5;
" 2>/dev/null || echo "Cassandra query failed"

echo ""
echo "========================================="
