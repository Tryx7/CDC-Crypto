#!/bin/bash

# Utility script for common operations

function show_menu() {
    echo "======================================"
    echo "Crypto Pipeline Utilities"
    echo "======================================"
    echo "1.  Start all services"
    echo "2.  Stop all services"
    echo "3.  Restart all services"
    echo "4.  View all logs"
    echo "5.  View service logs (interactive)"
    echo "6.  Check service status"
    echo "7.  Setup/Reset connectors"
    echo "8.  Query PostgreSQL"
    echo "9.  Query Cassandra"
    echo "10. View Kafka topics"
    echo "11. View Kafka messages"
    echo "12. Backup PostgreSQL"
    echo "13. Backup Cassandra"
    echo "14. Clean old data"
    echo "15. View resource usage"
    echo "16. Full health check"
    echo "17. Exit"
    echo "======================================"
}

function start_services() {
    echo "Starting all services..."
    docker compose up -d
    echo "Services started. Use option 6 to check status."
}

function stop_services() {
    echo "Stopping all services..."
    docker compose down
    echo "Services stopped."
}

function restart_services() {
    echo "Restarting all services..."
    docker compose restart
    echo "Services restarted."
}

function view_all_logs() {
    echo "Viewing all logs (Ctrl+C to exit)..."
    docker compose logs -f
}

function view_service_logs() {
    echo "Available services:"
    docker compose ps --format "{{.Service}}"
    echo ""
    read -p "Enter service name: " service
    docker compose logs -f "$service"
}

function check_status() {
    echo "Service Status:"
    docker compose ps
}

function setup_connectors() {
    echo "Setting up Debezium and Cassandra connectors..."
    
    # Check if Kafka Connect is ready
    until curl -s http://localhost:8083/ > /dev/null; do
        echo "Waiting for Kafka Connect..."
        sleep 5
    done
    
    # Delete existing connectors
    echo "Removing existing connectors..."
    curl -X DELETE http://localhost:8083/connectors/crypto-postgres-connector 2>/dev/null
    curl -X DELETE http://localhost:8083/connectors/cassandra-sink-latest-prices 2>/dev/null
    curl -X DELETE http://localhost:8083/connectors/cassandra-sink-ticker-24h 2>/dev/null
    curl -X DELETE http://localhost:8083/connectors/cassandra-sink-order-book 2>/dev/null
    curl -X DELETE http://localhost:8083/connectors/cassandra-sink-recent-trades 2>/dev/null
    curl -X DELETE http://localhost:8083/connectors/cassandra-sink-klines 2>/dev/null
    
    sleep 5
    
    # Run setup script
    if [ -f "./setup-connectors.sh" ]; then
        bash ./setup-connectors.sh
    else
        echo "Error: setup-connectors.sh not found!"
    fi
}

function query_postgres() {
    echo "PostgreSQL Quick Queries:"
    echo "1. Show table row counts"
    echo "2. Show latest prices"
    echo "3. Show top gainers"
    echo "4. Show recent trades (BTC)"
    echo "5. Custom query"
    echo ""
    read -p "Select option: " opt
    
    case $opt in
        1)
            docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
                SELECT 'latest_prices' as table_name, COUNT(*) as rows FROM latest_prices
                UNION ALL SELECT 'ticker_24h', COUNT(*) FROM ticker_24h
                UNION ALL SELECT 'order_book', COUNT(*) FROM order_book
                UNION ALL SELECT 'recent_trades', COUNT(*) FROM recent_trades
                UNION ALL SELECT 'klines', COUNT(*) FROM klines;
            "
            ;;
        2)
            docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
                SELECT symbol, price, timestamp 
                FROM latest_prices 
                WHERE timestamp >= NOW() - INTERVAL '5 minutes'
                ORDER BY timestamp DESC;
            "
            ;;
        3)
            docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
                SELECT symbol, price_change_percent, last_price, volume
                FROM ticker_24h
                WHERE timestamp >= NOW() - INTERVAL '5 minutes'
                ORDER BY price_change_percent DESC
                LIMIT 10;
            "
            ;;
        4)
            docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
                SELECT trade_id, price, qty, trade_time
                FROM recent_trades
                WHERE symbol = 'BTCUSDT'
                ORDER BY trade_time DESC
                LIMIT 20;
            "
            ;;
        5)
            read -p "Enter SQL query: " query
            docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "$query"
            ;;
    esac
}

function query_cassandra() {
    echo "Cassandra Quick Queries:"
    echo "1. Show table row counts"
    echo "2. Show latest prices"
    echo "3. Show klines data"
    echo "4. Custom query"
    echo ""
    read -p "Select option: " opt
    
    case $opt in
        1)
            docker exec -it crypto_cassandra cqlsh -e "
                SELECT COUNT(*) FROM crypto_analytics.latest_prices;
                SELECT COUNT(*) FROM crypto_analytics.ticker_24h;
            "
            ;;
        2)
            docker exec -it crypto_cassandra cqlsh -e "
                SELECT symbol, timestamp, price 
                FROM crypto_analytics.latest_prices 
                LIMIT 20;
            "
            ;;
        3)
            docker exec -it crypto_cassandra cqlsh -e "
                SELECT symbol, interval, open_time, close_price 
                FROM crypto_analytics.klines 
                WHERE symbol = 'BTCUSDT' AND interval = '1h'
                LIMIT 24;
            "
            ;;
        4)
            read -p "Enter CQL query: " query
            docker exec -it crypto_cassandra cqlsh -e "$query"
            ;;
    esac
}

function view_kafka_topics() {
    echo "Kafka Topics:"
    docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list
}

function view_kafka_messages() {
    echo "Available crypto topics:"
    docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list | grep crypto
    echo ""
    read -p "Enter topic name: " topic
    echo "Viewing messages (Ctrl+C to exit)..."
    docker exec crypto_kafka kafka-console-consumer \
        --bootstrap-server localhost:9092 \
        --topic "$topic" \
        --from-beginning \
        --max-messages 10
}

function backup_postgres() {
    timestamp=$(date +%Y%m%d_%H%M%S)
    backup_file="postgres_backup_${timestamp}.sql"
    echo "Creating PostgreSQL backup: $backup_file"
    docker exec crypto_postgres pg_dump -U crypto_admin crypto_pipeline > "$backup_file"
    echo "Backup created: $backup_file"
}

function backup_cassandra() {
    timestamp=$(date +%Y%m%d_%H%M%S)
    echo "Creating Cassandra snapshot: crypto_backup_${timestamp}"
    docker exec crypto_cassandra nodetool snapshot -t "crypto_backup_${timestamp}" crypto_analytics
    echo "Snapshot created. Find it in Cassandra data directory."
}

function clean_old_data() {
    echo "WARNING: This will delete data older than 30 days!"
    read -p "Continue? (yes/no): " confirm
    
    if [ "$confirm" == "yes" ]; then
        echo "Cleaning PostgreSQL data..."
        docker exec -it crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "
            DELETE FROM latest_prices WHERE timestamp < NOW() - INTERVAL '30 days';
            DELETE FROM ticker_24h WHERE timestamp < NOW() - INTERVAL '30 days';
            DELETE FROM order_book WHERE timestamp < NOW() - INTERVAL '30 days';
            DELETE FROM recent_trades WHERE timestamp < NOW() - INTERVAL '30 days';
            DELETE FROM klines WHERE timestamp < NOW() - INTERVAL '30 days';
        "
        echo "Old data cleaned."
    else
        echo "Operation cancelled."
    fi
}

function view_resources() {
    echo "Docker Resource Usage:"
    docker stats --no-stream
}

function health_check() {
    if [ -f "./monitor.sh" ]; then
        bash ./monitor.sh
    else
        echo "Error: monitor.sh not found!"
    fi
}

# Main loop
while true; do
    show_menu
    read -p "Select option (1-17): " choice
    echo ""
    
    case $choice in
        1) start_services ;;
        2) stop_services ;;
        3) restart_services ;;
        4) view_all_logs ;;
        5) view_service_logs ;;
        6) check_status ;;
        7) setup_connectors ;;
        8) query_postgres ;;
        9) query_cassandra ;;
        10) view_kafka_topics ;;
        11) view_kafka_messages ;;
        12) backup_postgres ;;
        13) backup_cassandra ;;
        14) clean_old_data ;;
        15) view_resources ;;
        16) health_check ;;
        17) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid option. Please try again." ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
    clear
done