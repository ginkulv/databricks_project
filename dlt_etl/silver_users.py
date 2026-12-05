from pyspark import pipelines as dp
from pyspark.sql.functions import col

dp.create_streaming_table("silver_users")

# История по user_id. Новая версия только если меняются name или changing_value.
dp.create_auto_cdc_flow(
    target="silver_users",
    source="bronze_users",
    keys=["user_id"],
    sequence_by=col("ingested_at"),
    stored_as_scd_type=2,
    track_history_except_column_list=["ingested_at"],
)
