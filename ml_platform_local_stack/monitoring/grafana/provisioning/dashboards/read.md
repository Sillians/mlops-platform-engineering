## Recommended dashboards (battle-tested)
### Spark dashboards

Spark Overview
- Grafana ID: 11350
- Shows:
    - Active applications
    - Executor count
    - JVM heap usage
    - CPU load
    - GC time

Spark Executors
- Grafana ID: 11351
- Shows:
  - Executor memory
  - Task failures
  - Shuffle read/write
  - Kafka backpressure symptoms


`Downloads`
```bash
curl -o grafana/provisioning/dashboards/spark/spark-overview.json \
https://grafana.com/api/dashboards/11350/revisions/1/download

curl -o grafana/provisioning/dashboards/spark/spark-executors.json \
https://grafana.com/api/dashboards/11351/revisions/1/download
```


### Kafka dashboards (JMX-based)

#### Kafka Broker Metrics
- Grafana ID: 721
- Requires JMX exporter on brokers

```bash
curl -o grafana/provisioning/dashboards/kafka/kafka-brokers.json \
https://grafana.com/api/dashboards/721/revisions/1/download
```

#### Kafka Consumer Lag (Streaming-critical)
Grafana ID: 7589
```bash
curl -o grafana/provisioning/dashboards/kafka/kafka-consumer-lag.json \
https://grafana.com/api/dashboards/7589/revisions/1/download
```

This one is extremely important for Spark Streaming health.


### What you’ll see (and why it matters)
#### Spark Streaming Health
- Executor memory pressure
- GC spikes (Kafka lag precursor)
- Task failures / restarts

#### Kafka Streaming
- Consumer lag per topic/partition
- Broker throughput
- Request latency spikes

#### Early warning signals
- Rising Kafka lag + flat executor count → scale workers
- GC time > 10% → increase executor memory
- Shuffle spikes → repartition or tune state store













