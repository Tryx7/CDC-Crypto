#!/bin/bash

echo "Waiting for Kafka Connect to be ready..."
until curl -s http://localhost:8083/ > /dev/null; do
    sleep 5
    echo "Waiting for Kafka Connect..."
done

echo "Kafka Connect is ready!"

# Register Debezium PostgreSQL Source Connector
echo "Registering Debezium PostgreSQL connector..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d @debezium-postgres-connector.json

# Wait a bit for topics to be created
sleep 10

# Create Cassandra Sink Connectors for each table
echo "Creating Cassandra sink connector for latest_prices..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
  "name": "cassandra-sink-latest-prices",
  "config": {
    "connector.class": "com.datastax.oss.kafka.sink.CassandraSinkConnector",
    "tasks.max": "1",
    "topics": "crypto.public.latest_prices",
    "contactPoints": "cassandra",
    "port": "9042",
    "loadBalancing.localDc": "datacenter1",
    "topic.crypto.public.latest_prices.crypto_analytics.latest_prices.mapping": "symbol=value.symbol,timestamp=value.timestamp,price=value.price,id=value.id,created_at=value.created_at",
    "topic.crypto.public.latest_prices.crypto_analytics.latest_prices.consistencyLevel": "LOCAL_QUORUM",
    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    "key.converter.schemas.enable": "false",
    "value.converter.schemas.enable": "false"
  }
}'

echo "Creating Cassandra sink connector for ticker_24h..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
  "name": "cassandra-sink-ticker-24h",
  "config": {
    "connector.class": "com.datastax.oss.kafka.sink.CassandraSinkConnector",
    "tasks.max": "1",
    "topics": "crypto.public.ticker_24h",
    "contactPoints": "cassandra",
    "port": "9042",
    "loadBalancing.localDc": "datacenter1",
    "topic.crypto.public.ticker_24h.crypto_analytics.ticker_24h.mapping": "symbol=value.symbol,timestamp=value.timestamp,price_change=value.price_change,price_change_percent=value.price_change_percent,weighted_avg_price=value.weighted_avg_price,prev_close_price=value.prev_close_price,last_price=value.last_price,last_qty=value.last_qty,bid_price=value.bid_price,bid_qty=value.bid_qty,ask_price=value.ask_price,ask_qty=value.ask_qty,open_price=value.open_price,high_price=value.high_price,low_price=value.low_price,volume=value.volume,quote_volume=value.quote_volume,open_time=value.open_time,close_time=value.close_time,first_id=value.first_id,last_id=value.last_id,count=value.count,id=value.id,created_at=value.created_at",
    "topic.crypto.public.ticker_24h.crypto_analytics.ticker_24h.consistencyLevel": "LOCAL_QUORUM",
    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    "key.converter.schemas.enable": "false",
    "value.converter.schemas.enable": "false"
  }
}'

echo "Creating Cassandra sink connector for order_book..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
  "name": "cassandra-sink-order-book",
  "config": {
    "connector.class": "com.datastax.oss.kafka.sink.CassandraSinkConnector",
    "tasks.max": "1",
    "topics": "crypto.public.order_book",
    "contactPoints": "cassandra",
    "port": "9042",
    "loadBalancing.localDc": "datacenter1",
    "topic.crypto.public.order_book.crypto_analytics.order_book.mapping": "symbol=value.symbol,timestamp=value.timestamp,last_update_id=value.last_update_id,bid_price=value.bid_price,bid_qty=value.bid_qty,ask_price=value.ask_price,ask_qty=value.ask_qty,side=value.side,id=value.id,created_at=value.created_at",
    "topic.crypto.public.order_book.crypto_analytics.order_book.consistencyLevel": "LOCAL_QUORUM",
    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    "key.converter.schemas.enable": "false",
    "value.converter.schemas.enable": "false"
  }
}'

echo "Creating Cassandra sink connector for recent_trades..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
  "name": "cassandra-sink-recent-trades",
  "config": {
    "connector.class": "com.datastax.oss.kafka.sink.CassandraSinkConnector",
    "tasks.max": "1",
    "topics": "crypto.public.recent_trades",
    "contactPoints": "cassandra",
    "port": "9042",
    "loadBalancing.localDc": "datacenter1",
    "topic.crypto.public.recent_trades.crypto_analytics.recent_trades.mapping": "symbol=value.symbol,timestamp=value.timestamp,trade_id=value.trade_id,price=value.price,qty=value.qty,quote_qty=value.quote_qty,trade_time=value.trade_time,is_buyer_maker=value.is_buyer_maker,id=value.id,created_at=value.created_at",
    "topic.crypto.public.recent_trades.crypto_analytics.recent_trades.consistencyLevel": "LOCAL_QUORUM",
    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    "key.converter.schemas.enable": "false",
    "value.converter.schemas.enable": "false"
  }
}'

echo "Creating Cassandra sink connector for klines..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
  "name": "cassandra-sink-klines",
  "config": {
    "connector.class": "com.datastax.oss.kafka.sink.CassandraSinkConnector",
    "tasks.max": "1",
    "topics": "crypto.public.klines",
    "contactPoints": "cassandra",
    "port": "9042",
    "loadBalancing.localDc": "datacenter1",
    "topic.crypto.public.klines.crypto_analytics.klines.mapping": "symbol=value.symbol,interval=value.interval,open_time=value.open_time,close_time=value.close_time,open_price=value.open_price,high_price=value.high_price,low_price=value.low_price,close_price=value.close_price,volume=value.volume,quote_asset_volume=value.quote_asset_volume,number_of_trades=value.number_of_trades,taker_buy_base_asset_volume=value.taker_buy_base_asset_volume,taker_buy_quote_asset_volume=value.taker_buy_quote_asset_volume,timestamp=value.timestamp,id=value.id,created_at=value.created_at",
    "topic.crypto.public.klines.crypto_analytics.klines.consistencyLevel": "LOCAL_QUORUM",
    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    "key.converter.schemas.enable": "false",
    "value.converter.schemas.enable": "false"
  }
}'

echo "All connectors registered successfully!"
echo "Check connector status with: curl http://localhost:8083/connectors"