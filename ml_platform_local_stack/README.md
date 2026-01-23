# FULL ML Platform Architecture (End-to_End)
### High-Level Architecture
                            ┌───────────────────────────┐
                            │        Grafana UI          │
                            └────────────▲──────────────┘
                                         │
                            ┌────────────┴──────────────┐
                            │        Prometheus          │
                            └──────▲─────────▲──────────┘
                                   │         │
                         JMX Metrics│         │HTTP Metrics
                                   │         │
        ┌──────────────┐   ┌───────┴───────┐ ┌──────────────┐
        │ Kafka Brokers│◄──► Spark Cluster │ │ Model Serving│
        │ (Streaming)  │   │ (Structured)  │ │  (FastAPI)  │
        └──────▲───────┘   └──────▲───────┘ └──────▲───────┘
               │                  │                │
               │                  │                │
        ┌──────┴───────┐  ┌───────┴───────┐ ┌──────┴───────┐
        │ Schema Reg.  │  │ Feature Store │ │ Redis (Online)│
        │ (Avro/JSON)  │  │   Feast       │ │               │
        └──────────────┘  │  Offline: S3  │ └──────────────┘
                            │  Online: Redis
                            └──────▲────────┘
                                   │
                       ┌───────────┴───────────┐
                       │   SeaweedFS (S3 API)   │
                       └───────────▲───────────┘
                                   │
                          ┌────────┴─────────┐
                          │     MLflow       │
                          │ Experiments &    │
                          │ Model Registry   │
                          └────────▲─────────┘
                                   │
                          ┌────────┴─────────┐
                          │    PostgreSQL     │
                          │ (Metadata Store) │
                          └──────────────────┘

                 ┌────────────────────────────────────┐
                 │            Prefect                  │
                 │  Orchestration / Scheduling         │
                 └────────────────────────────────────┘



## Final architecture mental model
Offline truth      →  SeaweedFS (S3)
Streaming updates  →  Kafka
Online serving     →  Redis (durable, TTL-bound)
Tracking & lineage →  MLflow + Postgres


## redis:
### Why these flags?
`-- appendonly yes` → survives restarts

`-- appendfsync everysec` → good durability / performance tradeoff

### Good uses
`-- Feature snapshots`

`-- Short-lived prediction context`

`-- Deduplication keys`

`-- Request-level caching`


## Spark
#### Versions are compatible with your original config
- Compatible with Spark 3.5.x
- Works with Kafka
- Works with Delta Lake
- Works with SeaweedFS (S3A)
- Deterministic (no runtime JAR downloads)
- Ready for scaling

| Component       | Version                    |
| --------------- | -------------------------- |
| Spark           | **3.5.7**                  |
| Scala           | **2.12**                   |
| Delta Lake      | **3.2.0**                  |
| Kafka connector | **3.5.1**                  |
| Hadoop AWS      | **3.3.4**                  |
| AWS SDK         | **1.12.262**               |
| S3              | **SeaweedFS (path-style)** |


## Why a spark-submit container?

- Keeps master/worker clean
- Lets you version jobs independently
- Works with CI/CD
- Mirrors Kubernetes-style Spark usage


### Spark master and worker
`docker compose up -d --build --scale spark-worker=3`
- Image built once
- Workers scale cleanly
- No race condition

- Spark Master UI → http://localhost:18080
- Workers scale infinitely
- No port conflicts

- Spark metrics in Prometheus
- Ready for Grafana dashboards

`Spark workers:`
- Register with the master internally
- Do NOT need host access
- Are monitored via Prometheus, not UI ports


This is the standard production choice for:
- Spark standalone
- Kafka
- Zookeeper
- Prometheus
- Redis
- SeaweedFS
- MLflow


| Layer                  | Service                           |
| ---------------------- | --------------------------------- |
| Storage                | SeaweedFS (S3-compatible)         |
| Metadata               | Postgres                          |
| Streaming              | Kafka (3 brokers)                 |
| Feature Store          | Feast (online Redis + offline S3) |
| Compute                | Spark (master/workers)            |
| Orchestration          | Prefect                           |
| Experiment tracking    | MLflow                            |
| Caching / Online Store | Redis                             |
| Observability          | Prometheus + Grafana              |
| Admin                  | pgAdmin                           |
| Init jobs              | bucket-init, kafka-init           |
| Monitoring             | JMX + Prometheus                  |
| Alertmanager           | 






#### Alertmanager
- Drift alerts
- Kafka consumer lag
- Spark executor loss
- Redis memory pressure
- MLflow outage
- Postgre disk usage


#### Model Serving / Inference Layer
- train
- track
- materialize features

| Option                    | When to use                       |
| ------------------------- | --------------------------------- |
| FastAPI inference service | Most common                       |
| BentoML                   | Model-centric serving             |
| MLflow Models + REST      | If you want tight MLflow coupling |

- feast online store is required
- Redis caching happens
- Predictions are logged



### Confluent Schema 
- Prevent silent breaking changes
- Essential for ML pipelines
- Enables validation at ingestion



#### Secrets Management
`Local-production SOTA options
| Tool                           | Why            |
| ------------------------------ | -------------- |
| **HashiCorp Vault (dev mode)** | Best long-term |
| SOPS + env injection           | Lightweight    |
| 1Password CLI                  | Dev-friendly   |


