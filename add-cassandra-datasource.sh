#!/bin/bash

echo "Adding Cassandra datasource to Grafana..."

# First, check if it already exists and delete it
EXISTING=$(curl -s http://admin:admin123@localhost:3000/api/datasources | jq '.[] | select(.name == "Cassandra") | .id')
if [ ! -z "$EXISTING" ]; then
    echo "Removing existing Cassandra datasource (ID: $EXISTING)..."
    curl -X DELETE http://admin:admin123@localhost:3000/api/datasources/$EXISTING
fi

# Add new Cassandra datasource
echo "Adding Cassandra datasource..."
RESULT=$(curl -X POST http://admin:admin123@localhost:3000/api/datasources \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Cassandra",
    "type": "hadesarchitect-cassandra-datasource",
    "access": "proxy",
    "url": "cassandra:9042",
    "jsonData": {
      "keyspace": "crypto_analytics",
      "consistency": "ONE",
      "user": "",
      "timeout": 30
    },
    "isDefault": false
  }')

echo $RESULT | jq

# Get the datasource ID
DS_ID=$(echo $RESULT | jq -r '.datasource.id // .id')

if [ "$DS_ID" != "null" ] && [ ! -z "$DS_ID" ]; then
    echo ""
    echo "✓ Cassandra datasource added (ID: $DS_ID)"
    
    # Test the datasource
    echo ""
    echo "Testing Cassandra connection..."
    curl -X POST http://admin:admin123@localhost:3000/api/datasources/$DS_ID/health
    echo ""
else
    echo ""
    echo "✗ Failed to add Cassandra datasource"
    echo "Response: $RESULT"
fi

echo ""
echo "Current datasources:"
curl -s http://admin:admin123@localhost:3000/api/datasources | jq '.[] | {id: .id, name: .name, type: .type}'

