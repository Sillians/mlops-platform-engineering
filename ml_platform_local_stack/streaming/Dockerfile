FROM apache/spark:3.5.7-python3

USER root

# Create JMX directory
RUN mkdir -p /opt/spark/jmx

# --------------------
# Add required JARs
# --------------------
ADD https://repo1.maven.org/maven2/io/delta/delta-spark_2.12/3.2.0/delta-spark_2.12-3.2.0.jar /opt/spark/jars/
ADD https://repo1.maven.org/maven2/org/apache/spark/spark-sql-kafka-0-10_2.12/3.5.1/spark-sql-kafka-0-10_2.12-3.5.1.jar /opt/spark/jars/
ADD https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.3.4/hadoop-aws-3.3.4.jar /opt/spark/jars/
ADD https://repo1.maven.org/maven2/com/amazonaws/aws-java-sdk-bundle/1.12.262/aws-java-sdk-bundle-1.12.262.jar /opt/spark/jars/
ADD https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/0.20.0/jmx_prometheus_javaagent-0.20.0.jar /opt/spark/jmx/

# Download JMX Prometheus agent (rename to stable filename)
ADD https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/0.20.0/jmx_prometheus_javaagent-0.20.0.jar \
    /opt/spark/jmx/jmx_prometheus_javaagent.jar

# --------------------
# Spark configuration
# --------------------
COPY conf/spark-defaults.conf /opt/spark/conf/spark-defaults.conf
COPY conf/jmx-spark.yaml /opt/spark/conf/jmx-spark.yaml

RUN chown -R spark:spark /opt/spark

USER spark


