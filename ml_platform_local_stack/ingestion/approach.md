# Kafka Ingestion Approach for MLOps Platform

## **Kafka Topic Addressing — Core Rule**

Inside Docker (containers):

```
bootstrap.servers = kafka:9092
```

Outside Docker (host machine):

```
bootstrap.servers = localhost:9092
```

> **Never mix these.**
> Containers must use the **service name**, not `localhost`.

---

## **1. Topic Naming Convention (SOTA)**

Use **domain-driven, intent-based topics**.

```
raw.market.trades
raw.market.quotes
features.engineered
features.online
predictions.tft
monitoring.drift
```

**Why**

* Clear ownership
* Easy ACLs later
* Scales to teams

---

## **2. Producers (Python)**

### **Kafka Producer Configuration**

```
bootstrap.servers = kafka:9092
```

### **Producing to a Specific Topic**

```
topic = "raw.market.trades"
```

> Topic is **just a string** — Kafka does not need pre-binding.

**Key practice**

* One producer can write to **multiple topics**
* Topic selection is business-logic driven

---

## **3. Consumers (Python)**

### **Consuming from a Topic**

```
topics = ["raw.market.trades"]
```

or multiple:

```
topics = [
  "raw.market.trades",
  "raw.market.quotes"
]
```

### **Consumer Group Rule**

```
group.id = "spark-bronze-consumers"
```

> Same group = load balancing
> Different group = independent replay

---

## **4. Spark Structured Streaming (Critical for Your Stack)**

### **Kafka Source**

```
.option("kafka.bootstrap.servers", "kafka:9092")
.option("subscribe", "raw.market.trades")
```

or multiple topics:

```
.option("subscribePattern", "raw.market.*")
```

**Best practice**

* Bronze layer: `raw.*`
* Silver layer: `features.*`
* Gold layer: `predictions.*`

---

## **5. Feast + Kafka (Feature Streaming)**

If streaming features:

```
.option("subscribe", "features.engineered")
```

Then write to:

* MinIO (offline)
* Redis (online)

Kafka is **upstream only**, not queried by Feast directly.

---

## **6. Prefect-Driven Jobs**

Topics are passed via **configuration**, not hard-coded.

### **config.yaml**

```
kafka:
  bootstrap_servers: kafka:9092
  topics:
    raw_trades: raw.market.trades
    raw_quotes: raw.market.quotes
    features: features.engineered
```

Prefect flow injects:

* Topic name
* Consumer group
* Offset policy

---

## **7. Topic Creation (Reproducibility Rule)**

Topics **must be created explicitly**.

Use your `kafka-init` container or script:

```
kafka-topics.sh \
  --bootstrap-server kafka:9092 \
  --create --if-not-exists \
  --topic raw.market.trades \
  --partitions 3 \
  --replication-factor 1
```

---

## **8. Common Mistakes (Avoid These)**

| Mistake                         | Result            |
| ------------------------------- | ----------------- |
| Using `localhost` in containers | ❌ No broker found |
| Hard-coding topic names         | ❌ Unmaintainable  |
| One giant topic                 | ❌ No scalability  |
| Sharing consumer group IDs      | ❌ Data loss       |
| No partition strategy           | ❌ Hot partitions  |

---

## **9. Recommended Topic Map for Your Platform**

| Layer            | Topics                |
| ---------------- | --------------------- |
| Ingestion        | `raw.market.*`        |
| Streaming Bronze | `bronze.market.*`     |
| Streaming Silver | `features.engineered` |
| Online Features  | `features.online`     |
| Predictions      | `predictions.tft`     |
| Monitoring       | `monitoring.drift`    |

---

## **10. Mental Model**

> **Kafka is a distributed log.
> Topics are named logs.
> Consumers choose which logs to read.**

---

## **Final Rule of Thumb**

> **Kafka topics are configuration, not code.**

Pass topic names via:

* `.env`
* YAML configs
* Prefect parameters

---


---

## **1. Core Principle (SOTA)**

> **Kafka topics should NEVER be hardcoded deep inside business logic.**

Instead:

* Topics are **declared centrally**
* Passed via **environment variables**
* Mapped to **logical stream names**
* Used consistently across **producers, Spark jobs, and consumers**

This gives:

* Easy evolution of pipelines
* Environment parity (local → staging → prod)
* Clear data contracts

---

## **2. Your Kafka Reality (from Docker Compose)**

From your compose file:

```yaml
kafka:
  container_name: kafka
  ports:
    - "9092:9092"
```

### Inside Docker Network

```text
bootstrap.servers = kafka:9092
```

### From Host Machine

```text
bootstrap.servers = localhost:9092
```

---

## **3. Canonical Topic Naming Convention (Strongly Recommended)**

Use **domain-based topic naming**:

```text
<domain>.<stage>.<event_type>
```

Examples for your platform:

```text
market.raw.trades
market.raw.quotes
market.features.ohlcv
market.features.technical
model.predictions.tft
monitoring.drift.features
monitoring.drift.predictions
```

This avoids:

* Topic sprawl
* Ambiguity
* Pipeline coupling

---

## **4. Central Topic Registry (CRITICAL)**

Create **one authoritative place** for topic definitions.

### 📁 `configs/kafka_topics.yaml`

```yaml
raw:
  trades: market.raw.trades
  quotes: market.raw.quotes

features:
  ohlcv: market.features.ohlcv
  technical: market.features.technical

predictions:
  tft: model.predictions.tft

monitoring:
  feature_drift: monitoring.drift.features
  prediction_drift: monitoring.drift.predictions
```

This file becomes the **contract** across the platform.

---

## **5. Environment Variable Wiring (Docker Compose)**

Inject topic names explicitly.

### Example (Spark, Producers, Consumers)

```yaml
environment:
  KAFKA_BOOTSTRAP_SERVERS: kafka:9092

  KAFKA_TOPIC_TRADES_RAW: market.raw.trades
  KAFKA_TOPIC_FEATURES_RAW: market.features.ohlcv
  KAFKA_TOPIC_PREDICTIONS: model.predictions.tft
```

This ensures:

* No magic strings
* Easy topic evolution
* Zero code changes for renames

---

## **6. Producer Pattern (Python)**

### Producer Configuration (SOTA)

```python
import os
from kafka import KafkaProducer

producer = KafkaProducer(
    bootstrap_servers=os.getenv("KAFKA_BOOTSTRAP_SERVERS"),
    value_serializer=lambda v: json.dumps(v).encode("utf-8"),
)
```

### Producing to a Topic

```python
producer.send(
    os.getenv("KAFKA_TOPIC_TRADES_RAW"),
    value=event_payload
)
```

This is:

* Explicit
* Config-driven
* Environment-safe

---

## **7. Consumer Pattern (Python / BentoML / FastAPI)**

```python
from kafka import KafkaConsumer
import os

consumer = KafkaConsumer(
    os.getenv("KAFKA_TOPIC_PREDICTIONS"),
    bootstrap_servers=os.getenv("KAFKA_BOOTSTRAP_SERVERS"),
    value_deserializer=lambda v: json.loads(v.decode("utf-8")),
    group_id="model-serving",
    auto_offset_reset="latest",
)
```

---

## **8. Spark Streaming (Correct Way)**

### Kafka Read

```python
spark.readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", os.getenv("KAFKA_BOOTSTRAP_SERVERS")) \
    .option("subscribe", os.getenv("KAFKA_TOPIC_FEATURES_RAW")) \
    .option("startingOffsets", "latest") \
    .load()
```

### Multi-topic Subscription (Advanced)

```python
.option(
    "subscribe",
    ",".join([
        os.getenv("KAFKA_TOPIC_TRADES_RAW"),
        os.getenv("KAFKA_TOPIC_FEATURES_RAW"),
    ])
)
```

---

## **9. Topic Creation Strategy (Your kafka-init is Good — Improve It)**

Current:

```bash
raw_events
features_raw
```

SOTA version:

```bash
kafka-topics.sh --bootstrap-server kafka:9092 --create --if-not-exists \
--topic market.raw.trades --partitions 3 --replication-factor 1 &&

kafka-topics.sh --bootstrap-server kafka:9092 --create --if-not-exists \
--topic market.features.ohlcv --partitions 3 --replication-factor 1 &&

kafka-topics.sh --bootstrap-server kafka:9092 --create --if-not-exists \
--topic model.predictions.tft --partitions 3 --replication-factor 1
```

---

## **10. Data Contracts (HIGHLY Recommended)**

Each topic should have:

* JSON Schema / Avro / Protobuf
* Versioned schema folder

📁 `schemas/market/raw/trades_v1.json`

This enables:

* Schema evolution
* Compatibility checks
* Drift detection hooks (Evidently)

---

## **11. How This Fits Your Full Platform**

| Component       | Kafka Usage                        |
| --------------- | ---------------------------------- |
| Kafka           | Event backbone                     |
| Spark Streaming | Feature engineering                |
| Feast           | Offline & online materialization   |
| TFT             | Trained on snapshots               |
| MLflow          | Model registry                     |
| BentoML/FastAPI | Consume predictions                |
| Evidently       | Consume monitoring topics          |
| Prefect         | Orchestrates producers & consumers |

---

## **12. Golden Rules (Memorize These)**

1. **Never hardcode topic names**
2. **One domain = one topic namespace**
3. **Environment variables > config files > code**
4. **Spark subscribes, producers publish**
5. **Schemas are contracts, not suggestions**

---


