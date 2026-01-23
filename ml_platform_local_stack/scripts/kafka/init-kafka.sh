#!/bin/bash

# Block until Kafka is ready
echo "Waiting for all 3 Kafka brokers to reach quorum..."
cub kafka-ready -b $KAFKA_BOOTSTRAP_SERVERS 3 60

# Array of topics to create: "name:partitions:replication_factor"
TOPICS=(
  "stock-trades:$TOPIC_PARTITIONS:$TOPIC_REPLICATION_FACTOR"
  "stock_features_raw:$TOPIC_PARTITIONS:$TOPIC_REPLICATION_FACTOR"
  "model_predictions:$TOPIC_PARTITIONS:$TOPIC_REPLICATION_FACTOR"
)

for topic in "${TOPICS[@]}"; do
  IFS=":" read -r name partitions rf <<< "$topic"
  
  echo "Checking/Creating topic: $name"
  kafka-topics.sh --bootstrap-server $KAFKA_BOOTSTRAP_SERVERS \
    --create --if-not-exists \
    --topic "$name" \
    --partitions "$partitions" \
    --replication-factor "$rf" \
    --config min.insync.replicas=2
done

echo "Kafka initialization complete. Mission is GO."





# # 2nd Approach if the above fails
# # KAFKA_BOOTSTRAP_SERVERS should be: 
# # kafka-broker-1:29092,kafka-broker-2:29093,kafka-broker-3:29094

# echo "Waiting for all 3 Kafka brokers to reach quorum..."
# # Syntax: cub kafka-ready <bootstrap_servers> <expected_brokers> <timeout_secs>
# cub kafka-ready -b $KAFKA_BOOTSTRAP_SERVERS 3 60

# if [ $? -eq 0 ]; then
#   echo "Cluster is GO. Initializing topics..."
  
#   # Create topics with Replication Factor 3 for high availability
#   # raw_events: Training data stream
#   # features_raw: Processed features for TFT encoder
#   kafka-topics.sh --bootstrap-server $KAFKA_BOOTSTRAP_SERVERS \
#     --create --if-not-exists \
#     --topic raw_events --partitions 3 --replication-factor 3
    
#   kafka-topics.sh --bootstrap-server $KAFKA_BOOTSTRAP_SERVERS \
#     --create --if-not-exists \
#     --topic features_raw --partitions 3 --replication-factor 3
    
#   echo "Kafka Initialization Complete."
# else
#   echo "Critical Failure: Kafka cluster did not reach quorum in time."
#   exit 1
# fi



# Internal (Container-to-Container): Your kafka-init script and your BentoML service (if running in Docker) 
# should use `kafka-broker-1:29092,kafka-broker-2:29093,kafka-broker-3:29094`.

# External (Host-to-Container): Your IDE, Jupyter Notebook, or a local Kafka GUI should use 
# `localhost:9092, localhost:9093, or localhost:9094`.