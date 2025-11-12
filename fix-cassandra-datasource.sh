#!/bin/bash

echo "Fixing Cassandra datasource..."

# Delete existing
curl -X DELETE http://admin:admin123@localhost:3000/api/datasources/2

# Get Cassandra container IP
CASSANDRA_IP=$(docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' crypto_cassandra)
echo "Cassandra IP: $CASSANDRA_IP"

# Test connection from Grafana
echo "Testing connection from Grafana container..."
docker exec crypto_grafana nc -zv cassandra 9042

# Add with correct configuration
echo ""
echo "Adding Cassandra datasource with fixed config..."
RESULT=$(curl -X POST http://admin:admin123@localhost:3000/api/datasources \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"Cassandra\",
    \"type\": \"hadesarchitect-cassandra-datasource\",
    \"access\": \"proxy\",
    \"url\": \"$CASSANDRA_IP:9042\",
    \"jsonData\": {
      \"keyspace\": \"crypto_analytics\",
      \"consistency\": \"ONE\",
      \"timeout\": 60,
      \"useSSL\": false
    },
    \"isDefault\": false
  }")

echo $RESULT | jq

DS_ID=$(echo $RESULT | jq -r '.datasource.id // .id')
echo ""
echo "Datasource ID: $DS_ID"

# Wait a moment
sleep 3

# Test again
echo ""
echo "Testing datasource..."
curl -X POST http://admin:admin123@localhost:3000/api/datasources/$DS_ID/health

