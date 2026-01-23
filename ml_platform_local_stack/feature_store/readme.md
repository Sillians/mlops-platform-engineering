## The Production Mental Model for Feast

In production you should think of Feast as:

| Layer         | Responsibility                    |
| ------------- | --------------------------------- |
| Control plane | Feature definitions, registry     |
| Data plane    | Offline store, online store       |
| Orchestration | Materialization, backfills        |
| Serving       | Online lookups (latency-critical) |


### Control Plane (Feature Registry)
Production approach
- Registry in object storage (SeaweedFS S3)
- Schema-isolated Postgres for metadata
- GitOps-driven feature definitions

### Offline Store (Analytics-grade)
- Kafka → Spark → S3
- Delta Lake
- Checkpoints in S3


### Online Store (Serving Path)
Redis Config
- Dedicated Redis instance for Feast
- TTLs per feature set
- Memory policy: allkeys-lru


### Materialization 
SOTA approach
- Orchestrated materialization


### Feast + Prefect architecture
```
Kafka → Spark (stream/batch)
            ↓
      Offline Store (Delta / S3)
            ↓
    Prefect Materialization Flow
            ↓
       Redis Online Store
```


### Observability (Very overlooked)
Track these explicitly
- Materialization duration
- Redis write latency
- Feature freshness
- Entity coverage %


### Store metrics in:
- Prometheus (job duration)
- MLflow (feature versions)
- Prefect UI (workflow state)


