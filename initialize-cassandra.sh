#!/bin/bash

echo "========================================="
echo "INITIALIZING CASSANDRA"
echo "========================================="
echo ""

echo "Creating keyspace and tables..."

docker exec crypto_cassandra cqlsh << 'CQLEOF'
-- Create keyspace
CREATE KEYSPACE IF NOT EXISTS crypto_analytics
WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

USE crypto_analytics;

-- Latest prices table
CREATE TABLE IF NOT EXISTS latest_prices (
    symbol text,
    timestamp timestamp,
    price decimal,
    id int,
    created_at timestamp,
    PRIMARY KEY ((symbol), timestamp)
) WITH CLUSTERING ORDER BY (timestamp DESC);

-- 24h ticker statistics table
CREATE TABLE IF NOT EXISTS ticker_24h (
    symbol text,
    timestamp timestamp,
    price_change decimal,
    price_change_percent decimal,
    weighted_avg_price decimal,
    prev_close_price decimal,
    last_price decimal,
    last_qty decimal,
    bid_price decimal,
    bid_qty decimal,
    ask_price decimal,
    ask_qty decimal,
    open_price decimal,
    high_price decimal,
    low_price decimal,
    volume decimal,
    quote_volume decimal,
    open_time bigint,
    close_time bigint,
    first_id bigint,
    last_id bigint,
    count int,
    id int,
    created_at timestamp,
    PRIMARY KEY ((symbol), timestamp)
) WITH CLUSTERING ORDER BY (timestamp DESC);

-- Order book table
CREATE TABLE IF NOT EXISTS order_book (
    symbol text,
    timestamp timestamp,
    last_update_id bigint,
    bid_price decimal,
    bid_qty decimal,
    ask_price decimal,
    ask_qty decimal,
    side text,
    id int,
    created_at timestamp,
    PRIMARY KEY ((symbol), timestamp)
) WITH CLUSTERING ORDER BY (timestamp DESC);

-- Recent trades table
CREATE TABLE IF NOT EXISTS recent_trades (
    symbol text,
    timestamp timestamp,
    trade_id bigint,
    price decimal,
    qty decimal,
    quote_qty decimal,
    trade_time bigint,
    is_buyer_maker boolean,
    id int,
    created_at timestamp,
    PRIMARY KEY ((symbol), timestamp, trade_id)
) WITH CLUSTERING ORDER BY (timestamp DESC, trade_id DESC);

-- Klines table
CREATE TABLE IF NOT EXISTS klines (
    symbol text,
    interval text,
    open_time bigint,
    close_time bigint,
    open_price decimal,
    high_price decimal,
    low_price decimal,
    close_price decimal,
    volume decimal,
    quote_asset_volume decimal,
    number_of_trades int,
    taker_buy_base_asset_volume decimal,
    taker_buy_quote_asset_volume decimal,
    timestamp timestamp,
    id int,
    created_at timestamp,
    PRIMARY KEY ((symbol, interval), open_time)
) WITH CLUSTERING ORDER BY (open_time DESC);

DESCRIBE KEYSPACE crypto_analytics;
CQLEOF

echo ""
echo "✓ Cassandra initialized successfully!"

