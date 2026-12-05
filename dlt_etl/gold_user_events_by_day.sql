CREATE OR REFRESH MATERIALIZED VIEW gold_user_events_by_day AS
SELECT
  u.user_id,
  to_date(e.timestamp) AS events_date,
  max(u.name) AS user_name,
  a.action_id,
  max(a.name) AS action_name,
  count(*) AS events_cnt,
  sum(e.amount) AS total_amount
FROM silver_events e
LEFT JOIN silver_actions a
  ON e.action_id = a.action_id
 AND a.__START_AT <= e.timestamp
 AND (a.__END_AT IS NULL OR a.__END_AT > e.timestamp)
LEFT JOIN silver_users u
  ON e.user_id = u.user_id
 AND u.__START_AT <= e.timestamp
 AND (u.__END_AT IS NULL OR u.__END_AT > e.timestamp)
GROUP BY
  u.user_id,
  a.action_id,
  to_date(e.timestamp);
