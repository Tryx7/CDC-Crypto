#!/bin/bash

echo "Creating Cassandra test dashboard..."

# Get Cassandra datasource UID
CASSANDRA_UID=$(curl -s http://admin:admin123@localhost:3000/api/datasources/name/Cassandra | jq -r '.uid')

if [ "$CASSANDRA_UID" == "null" ] || [ -z "$CASSANDRA_UID" ]; then
    echo "ERROR: Cassandra datasource not found!"
    echo "Please run: ./add-cassandra-datasource.sh first"
    exit 1
fi

echo "Using Cassandra datasource UID: $CASSANDRA_UID"

curl -X POST http://admin:admin123@localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d "{
  \"dashboard\": {
    \"title\": \"Cassandra Data Test\",
    \"tags\": [\"cassandra\", \"test\"],
    \"timezone\": \"browser\",
    \"refresh\": \"10s\",
    \"panels\": [
      {
        \"id\": 1,
        \"title\": \"Cassandra - Latest Prices (Raw CQL)\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 10, \"w\": 24, \"x\": 0, \"y\": 0},
        \"datasource\": {
          \"type\": \"hadesarchitect-cassandra-datasource\",
          \"uid\": \"$CASSANDRA_UID\"
        },
        \"targets\": [
          {
            \"refId\": \"A\",
            \"datasource\": {
              \"type\": \"hadesarchitect-cassandra-datasource\",
              \"uid\": \"$CASSANDRA_UID\"
            },
            \"rawQuery\": true,
            \"query\": \"SELECT symbol, timestamp, price FROM crypto_analytics.latest_prices LIMIT 20\"
          }
        ]
      },
      {
        \"id\": 2,
        \"title\": \"Cassandra - Data Count by Symbol\",
        \"type\": \"table\",
        \"gridPos\": {\"h\": 10, \"w\": 24, \"x\": 0, \"y\": 10},
        \"datasource\": {
          \"type\": \"hadesarchitect-cassandra-datasource\",
          \"uid\": \"$CASSANDRA_UID\"
        },
        \"targets\": [
          {
            \"refId\": \"A\",
            \"rawQuery\": true,
            \"query\": \"SELECT symbol, COUNT(*) as count FROM crypto_analytics.latest_prices GROUP BY symbol\"
          }
        ]
      }
    ]
  },
  \"overwrite\": false
}"

echo ""
echo "Cassandra test dashboard created!"
echo "Check: http://localhost:3000/dashboards"

