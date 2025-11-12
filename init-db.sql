-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table for latest prices
CREATE TABLE IF NOT EXISTS latest_prices (
    id SERIAL PRIMARY KEY,
    symbol VARCHAR(20) NOT NULL,
    price DECIMAL(20, 8) NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_latest_prices_symbol ON latest_prices(symbol);
CREATE INDEX idx_latest_prices_timestamp ON latest_prices(timestamp);

-- Table for 24h ticker statistics
CREATE TABLE IF NOT EXISTS ticker_24h (
    id SERIAL PRIMARY KEY,
    symbol VARCHAR(20) NOT NULL,
    price_change DECIMAL(20, 8),
    price_change_percent DECIMAL(10, 4),
    weighted_avg_price DECIMAL(20, 8),
    prev_close_price DECIMAL(20, 8),
    last_price DECIMAL(20, 8),
    last_qty DECIMAL(20, 8),
    bid_price DECIMAL(20, 8),
    bid_qty DECIMAL(20, 8),
    ask_price DECIMAL(20, 8),
    ask_qty DECIMAL(20, 8),
    open_price DECIMAL(20, 8),
    high_price DECIMAL(20, 8),
    low_price DECIMAL(20, 8),
    volume DECIMAL(20, 8),
    quote_volume DECIMAL(20, 8),
    open_time BIGINT,
    close_time BIGINT,
    first_id BIGINT,
    last_id BIGINT,
    count INTEGER,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_ticker_24h_symbol ON ticker_24h(symbol);
CREATE INDEX idx_ticker_24h_timestamp ON ticker_24h(timestamp);
CREATE INDEX idx_ticker_24h_price_change_percent ON ticker_24h(price_change_percent DESC);

-- Table for order book depth
CREATE TABLE IF NOT EXISTS order_book (
    id SERIAL PRIMARY KEY,
    symbol VARCHAR(20) NOT NULL,
    last_update_id BIGINT,
    bid_price DECIMAL(20, 8),
    bid_qty DECIMAL(20, 8),
    ask_price DECIMAL(20, 8),
    ask_qty DECIMAL(20, 8),
    side VARCHAR(4), -- 'BID' or 'ASK'
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_order_book_symbol ON order_book(symbol);
CREATE INDEX idx_order_book_timestamp ON order_book(timestamp);

-- Table for recent trades
CREATE TABLE IF NOT EXISTS recent_trades (
    id SERIAL PRIMARY KEY,
    trade_id BIGINT UNIQUE,
    symbol VARCHAR(20) NOT NULL,
    price DECIMAL(20, 8) NOT NULL,
    qty DECIMAL(20, 8) NOT NULL,
    quote_qty DECIMAL(20, 8),
    trade_time BIGINT,
    is_buyer_maker BOOLEAN,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_recent_trades_symbol ON recent_trades(symbol);
CREATE INDEX idx_recent_trades_timestamp ON recent_trades(timestamp);
CREATE INDEX idx_recent_trades_trade_id ON recent_trades(trade_id);

-- Table for candlestick/kline data
CREATE TABLE IF NOT EXISTS klines (
    id SERIAL PRIMARY KEY,
    symbol VARCHAR(20) NOT NULL,
    interval VARCHAR(10) NOT NULL, -- e.g., '1m', '5m', '1h', '1d'
    open_time BIGINT NOT NULL,
    close_time BIGINT NOT NULL,
    open_price DECIMAL(20, 8) NOT NULL,
    high_price DECIMAL(20, 8) NOT NULL,
    low_price DECIMAL(20, 8) NOT NULL,
    close_price DECIMAL(20, 8) NOT NULL,
    volume DECIMAL(20, 8) NOT NULL,
    quote_asset_volume DECIMAL(20, 8),
    number_of_trades INTEGER,
    taker_buy_base_asset_volume DECIMAL(20, 8),
    taker_buy_quote_asset_volume DECIMAL(20, 8),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(symbol, interval, open_time)
);

CREATE INDEX idx_klines_symbol ON klines(symbol);
CREATE INDEX idx_klines_interval ON klines(interval);
CREATE INDEX idx_klines_open_time ON klines(open_time);
CREATE INDEX idx_klines_timestamp ON klines(timestamp);

-- Create replica identity for CDC
ALTER TABLE latest_prices REPLICA IDENTITY FULL;
ALTER TABLE ticker_24h REPLICA IDENTITY FULL;
ALTER TABLE order_book REPLICA IDENTITY FULL;
ALTER TABLE recent_trades REPLICA IDENTITY FULL;
ALTER TABLE klines REPLICA IDENTITY FULL;

-- Grant privileges
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO crypto_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO crypto_admin;