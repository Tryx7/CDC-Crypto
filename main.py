import os
import time
import requests
import psycopg2
from datetime import datetime
import logging
import schedule

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Configuration
POSTGRES_HOST = os.getenv('POSTGRES_HOST', 'localhost')
POSTGRES_PORT = os.getenv('POSTGRES_PORT', '5432')
POSTGRES_USER = os.getenv('POSTGRES_USER', 'crypto_admin')
POSTGRES_PASSWORD = os.getenv('POSTGRES_PASSWORD', 'password')
POSTGRES_DB = os.getenv('POSTGRES_DB', 'crypto_pipeline')
BINANCE_API_BASE_URL = os.getenv('BINANCE_API_BASE_URL', 'https://api.binance.com')
FETCH_INTERVAL = int(os.getenv('FETCH_INTERVAL', '60'))

# Top cryptocurrencies to track
SYMBOLS = ['BTCUSDT', 'ETHUSDT', 'BNBUSDT', 'ADAUSDT', 'SOLUSDT', 
           'XRPUSDT', 'DOTUSDT', 'DOGEUSDT', 'AVAXUSDT', 'MATICUSDT']

class BinanceDataFetcher:
    def __init__(self):
        self.base_url = BINANCE_API_BASE_URL
        self.conn = None
        self.connect_db()
    
    def connect_db(self):
        """Connect to PostgreSQL database"""
        max_retries = 10
        retry_count = 0
        
        while retry_count < max_retries:
            try:
                self.conn = psycopg2.connect(
                    host=POSTGRES_HOST,
                    port=POSTGRES_PORT,
                    user=POSTGRES_USER,
                    password=POSTGRES_PASSWORD,
                    database=POSTGRES_DB
                )
                logger.info("Successfully connected to PostgreSQL")
                return
            except psycopg2.OperationalError as e:
                retry_count += 1
                logger.warning(f"Database connection attempt {retry_count}/{max_retries} failed: {e}")
                time.sleep(5)
        
        raise Exception("Failed to connect to database after multiple attempts")
    
    def fetch_latest_prices(self):
        """Fetch latest prices for tracked symbols"""
        try:
            response = requests.get(f"{self.base_url}/api/v3/ticker/price")
            response.raise_for_status()
            data = response.json()
            
            cursor = self.conn.cursor()
            timestamp = datetime.now()
            
            for item in data:
                if item['symbol'] in SYMBOLS:
                    cursor.execute(
                        """
                        INSERT INTO latest_prices (symbol, price, timestamp)
                        VALUES (%s, %s, %s)
                        """,
                        (item['symbol'], float(item['price']), timestamp)
                    )
            
            self.conn.commit()
            cursor.close()
            logger.info(f"Inserted {len(SYMBOLS)} latest prices")
            
        except Exception as e:
            logger.error(f"Error fetching latest prices: {e}")
            self.conn.rollback()
    
    def fetch_24h_ticker(self):
        """Fetch 24h ticker statistics"""
        try:
            response = requests.get(f"{self.base_url}/api/v3/ticker/24hr")
            response.raise_for_status()
            data = response.json()
            
            cursor = self.conn.cursor()
            timestamp = datetime.now()
            
            for item in data:
                if item['symbol'] in SYMBOLS:
                    cursor.execute(
                        """
                        INSERT INTO ticker_24h (
                            symbol, price_change, price_change_percent, weighted_avg_price,
                            prev_close_price, last_price, last_qty, bid_price, bid_qty,
                            ask_price, ask_qty, open_price, high_price, low_price,
                            volume, quote_volume, open_time, close_time, first_id,
                            last_id, count, timestamp
                        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                        """,
                        (
                            item['symbol'], float(item['priceChange']), 
                            float(item['priceChangePercent']), float(item['weightedAvgPrice']),
                            float(item['prevClosePrice']), float(item['lastPrice']),
                            float(item['lastQty']), float(item['bidPrice']),
                            float(item['bidQty']), float(item['askPrice']),
                            float(item['askQty']), float(item['openPrice']),
                            float(item['highPrice']), float(item['lowPrice']),
                            float(item['volume']), float(item['quoteVolume']),
                            int(item['openTime']), int(item['closeTime']),
                            int(item['firstId']), int(item['lastId']),
                            int(item['count']), timestamp
                        )
                    )
            
            self.conn.commit()
            cursor.close()
            logger.info(f"Inserted {len(SYMBOLS)} 24h ticker stats")
            
        except Exception as e:
            logger.error(f"Error fetching 24h ticker: {e}")
            self.conn.rollback()
    
    def fetch_order_book(self, symbol, limit=10):
        """Fetch order book depth for a symbol"""
        try:
            response = requests.get(
                f"{self.base_url}/api/v3/depth",
                params={'symbol': symbol, 'limit': limit}
            )
            response.raise_for_status()
            data = response.json()
            
            cursor = self.conn.cursor()
            timestamp = datetime.now()
            
            # Insert bids
            for bid in data['bids'][:5]:
                cursor.execute(
                    """
                    INSERT INTO order_book (
                        symbol, last_update_id, bid_price, bid_qty, side, timestamp
                    ) VALUES (%s, %s, %s, %s, %s, %s)
                    """,
                    (symbol, data['lastUpdateId'], float(bid[0]), 
                     float(bid[1]), 'BID', timestamp)
                )
            
            # Insert asks
            for ask in data['asks'][:5]:
                cursor.execute(
                    """
                    INSERT INTO order_book (
                        symbol, last_update_id, ask_price, ask_qty, side, timestamp
                    ) VALUES (%s, %s, %s, %s, %s, %s)
                    """,
                    (symbol, data['lastUpdateId'], float(ask[0]), 
                     float(ask[1]), 'ASK', timestamp)
                )
            
            self.conn.commit()
            cursor.close()
            
        except Exception as e:
            logger.error(f"Error fetching order book for {symbol}: {e}")
            self.conn.rollback()
    
    def fetch_recent_trades(self, symbol, limit=100):
        """Fetch recent trades for a symbol"""
        try:
            response = requests.get(
                f"{self.base_url}/api/v3/trades",
                params={'symbol': symbol, 'limit': limit}
            )
            response.raise_for_status()
            data = response.json()
            
            cursor = self.conn.cursor()
            timestamp = datetime.now()
            
            for trade in data:
                cursor.execute(
                    """
                    INSERT INTO recent_trades (
                        trade_id, symbol, price, qty, quote_qty, 
                        trade_time, is_buyer_maker, timestamp
                    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                    ON CONFLICT (trade_id) DO NOTHING
                    """,
                    (
                        int(trade['id']), symbol, float(trade['price']),
                        float(trade['qty']), float(trade['quoteQty']),
                        int(trade['time']), trade['isBuyerMaker'], timestamp
                    )
                )
            
            self.conn.commit()
            cursor.close()
            
        except Exception as e:
            logger.error(f"Error fetching recent trades for {symbol}: {e}")
            self.conn.rollback()
    
    def fetch_klines(self, symbol, interval='1h', limit=100):
        """Fetch candlestick/kline data"""
        try:
            response = requests.get(
                f"{self.base_url}/api/v3/klines",
                params={'symbol': symbol, 'interval': interval, 'limit': limit}
            )
            response.raise_for_status()
            data = response.json()
            
            cursor = self.conn.cursor()
            timestamp = datetime.now()
            
            for kline in data:
                cursor.execute(
                    """
                    INSERT INTO klines (
                        symbol, interval, open_time, close_time, open_price,
                        high_price, low_price, close_price, volume,
                        quote_asset_volume, number_of_trades,
                        taker_buy_base_asset_volume, taker_buy_quote_asset_volume, timestamp
                    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                    ON CONFLICT (symbol, interval, open_time) DO UPDATE SET
                        close_time = EXCLUDED.close_time,
                        close_price = EXCLUDED.close_price,
                        high_price = EXCLUDED.high_price,
                        low_price = EXCLUDED.low_price,
                        volume = EXCLUDED.volume,
                        timestamp = EXCLUDED.timestamp
                    """,
                    (
                        symbol, interval, int(kline[0]), int(kline[6]),
                        float(kline[1]), float(kline[2]), float(kline[3]),
                        float(kline[4]), float(kline[5]), float(kline[7]),
                        int(kline[8]), float(kline[9]), float(kline[10]), timestamp
                    )
                )
            
            self.conn.commit()
            cursor.close()
            
        except Exception as e:
            logger.error(f"Error fetching klines for {symbol}: {e}")
            self.conn.rollback()
    
    def fetch_all_data(self):
        """Fetch all data types"""
        logger.info("Starting data fetch cycle...")
        
        # Fetch general data
        self.fetch_latest_prices()
        self.fetch_24h_ticker()
        
        # Fetch symbol-specific data
        for symbol in SYMBOLS:
            self.fetch_order_book(symbol)
            self.fetch_recent_trades(symbol, limit=50)
            self.fetch_klines(symbol, interval='1h', limit=24)
        
        logger.info("Data fetch cycle completed")
    
    def run(self):
        """Run the fetcher"""
        logger.info("Starting Binance Data Fetcher...")
        logger.info(f"Fetch interval: {FETCH_INTERVAL} seconds")
        logger.info(f"Tracking symbols: {', '.join(SYMBOLS)}")
        
        # Initial fetch
        self.fetch_all_data()
        
        # Schedule periodic fetches
        schedule.every(FETCH_INTERVAL).seconds.do(self.fetch_all_data)
        
        while True:
            schedule.run_pending()
            time.sleep(1)

if __name__ == "__main__":
    fetcher = BinanceDataFetcher()
    fetcher.run()