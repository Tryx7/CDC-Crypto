#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "======================================"
echo "Crypto Pipeline Health Check"
echo "======================================"
echo ""

# Function to check service health
check_service() {
    local service=$1
    local status=$(docker compose ps $service --format "{{.Status}}" 2>/dev/null)
    
    if [[ $status == *"Up"* ]]; then
        echo -e "${GREEN}✓${NC} $service: Running"
        return 0
    else
        echo -e "${RED}✗${NC} $service: Not running"
        return 1
    fi
}

# Function to check endpoint
check_endpoint() {
    local name=$1
    local url=$2
    
    if curl -sf "$url" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $name: Accessible at $url"
        return 0
    else
        echo -e "${RED}✗${NC} $name: Not accessible at $url"
        return 1
    fi
}

echo "1. Docker Services Status"
echo "-------------------------"
check_service "postgres"
check_service "cassandra"
check_service "zookeeper"
check_service "kafka"
check_service "kafka-connect"
check_service "kafka-ui"
check_service "grafana"
check_service "crypto-fetcher"
echo ""

echo "2. Service Endpoints"
echo "-------------------"
check_endpoint "Kafka Connect API" "http://localhost:8083/"
check_endpoint "Kafka UI" "http://localhost:8080/"
check_endpoint "Grafana" "http://localhost:3000/api/health"
echo ""

echo "3. PostgreSQL Database"
echo "---------------------"
if docker exec crypto_postgres psql -U crypto_admin -d crypto_pipeline -c "SELECT 1" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} PostgreSQL: Connection successful"
    
    # Get row counts
    echo ""
    echo "Table Row Counts:"
    docker exec -t crypto_postgres psql -U crypto_admin -d crypto_pipeline -t -c "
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
    " | grep -v "^$"
else
    echo -e "${RED}✗${NC} PostgreSQL: Connection failed"
fi
echo ""

echo "4. Cassandra Database"
echo "--------------------"
if docker exec crypto_cassandra cqlsh -e "DESCRIBE KEYSPACE crypto_analytics" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Cassandra: Connection successful"
    echo -e "${GREEN}✓${NC} Keyspace 'crypto_analytics' exists"
else
    echo -e "${RED}✗${NC} Cassandra: Connection failed or keyspace missing"
fi
echo ""

echo "5. Kafka Topics"
echo "--------------"
topics=$(docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list 2>/dev/null | grep -c "crypto.public")
if [ $topics -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Found $topics crypto topics"
    echo ""
    echo "Available topics:"
    docker exec crypto_kafka kafka-topics --bootstrap-server localhost:9092 --list 2>/dev/null | grep "crypto.public"
else
    echo -e "${YELLOW}⚠${NC} No crypto topics found yet"
fi
echo ""

echo "6. Kafka Connect Connectors"
echo "---------------------------"
connectors=$(curl -s http://localhost:8083/connectors 2>/dev/null)
if [ $? -eq 0 ]; then
    connector_count=$(echo $connectors | jq length 2>/dev/null || echo 0)
    echo -e "${GREEN}✓${NC} Kafka Connect API accessible"
    echo "Active connectors: $connector_count"
    
    if [ $connector_count -gt 0 ]; then
        echo ""
        echo "Connector Status:"
        for connector in $(echo $connectors | jq -r '.[]' 2>/dev/null); do
            status=$(curl -s http://localhost:8083/connectors/$connector/status 2>/dev/null | jq -r '.connector.state' 2>/dev/null)
            if [ "$status" == "RUNNING" ]; then
                echo -e "  ${GREEN}✓${NC} $connector: $status"
            else
                echo -e "  ${RED}✗${NC} $connector: $status"
            fi
        done
    else
        echo -e "${YELLOW}⚠${NC} No connectors registered yet"
    fi
else
    echo -e "${RED}✗${NC} Kafka Connect API not accessible"
fi
echo ""

echo "7. Data Fetcher Status"
echo "---------------------"
fetcher_running=$(docker compose ps crypto-fetcher --format "{{.Status}}" 2>/dev/null)
if [[ $fetcher_running == *"Up"* ]]; then
    echo -e "${GREEN}✓${NC} Crypto Fetcher: Running"
    
    # Check recent logs for fetch activity
    recent_fetch=$(docker compose logs --tail=50 crypto-fetcher 2>/dev/null | grep -c "Data fetch cycle completed")
    if [ $recent_fetch -gt 0 ]; then
        echo -e "${GREEN}✓${NC} Recent fetch activity detected ($recent_fetch cycles in recent logs)"
    else
        echo -e "${YELLOW}⚠${NC} No recent fetch activity detected"
    fi
else
    echo -e "${RED}✗${NC} Crypto Fetcher: Not running"
fi
echo ""

echo "8. Resource Usage"
echo "----------------"
docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" | grep -E "NAME|crypto_"
echo ""

echo "9. Recent Errors"
echo "---------------"
error_count=$(docker compose logs --tail=100 2>/dev/null | grep -i "error" | wc -l)
if [ $error_count -eq 0 ]; then
    echo -e "${GREEN}✓${NC} No recent errors in logs"
else
    echo -e "${YELLOW}⚠${NC} Found $error_count error messages in recent logs"
    echo ""
    echo "Sample errors:"
    docker compose logs --tail=100 2>/dev/null | grep -i "error" | tail -5
fi
echo ""

echo "======================================"
echo "Health Check Complete"
echo "======================================"
echo ""
echo "Quick Commands:"
echo "  View logs: docker compose logs -f [service-name]"
echo "  Restart service: docker compose restart [service-name]"
echo "  Check connectors: curl http://localhost:8083/connectors"
echo "  Access Kafka UI: http://localhost:8080"
echo "  Access Grafana: http://localhost:3000"
echo ""