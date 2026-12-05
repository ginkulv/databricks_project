from pyspark import pipelines as dp
from pyspark.sql.functions import col

dp.create_streaming_table("silver_events")

# Один актуальный ряд на event_id: последняя загрузка побеждает.
dp.create_auto_cdc_flow(
    target="silver_events",
    source="bronze_events",
    keys=["event_id"],
    sequence_by=col("ingested_at"),
    stored_as_scd_type=1,
)
