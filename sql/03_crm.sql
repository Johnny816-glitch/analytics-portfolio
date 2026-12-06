CREATE VIEW crm_audit AS
WITH ranked AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY lead_id ORDER BY updated_at DESC,row_id DESC) AS priority
 FROM crm_raw
)
SELECT row_id,lead_id,team,updated_at,
 CASE WHEN lower(trim(stage)) IN ('new','booked','attended','closed') THEN lower(trim(stage)) END AS stage,
 CASE WHEN lower(trim(email)) GLOB '?*@example.test' THEN lower(trim(email)) END AS email,
 CASE WHEN priority=1 THEN 1 ELSE 0 END AS canonical
FROM ranked;
CREATE VIEW crm_quality AS
SELECT team,COUNT(*) AS raw_rows,SUM(canonical) AS unique_leads,
       COUNT(*)-SUM(canonical) AS duplicates,
       SUM(canonical*(stage IS NULL)) AS invalid_stage,
       SUM(canonical*(email IS NULL)) AS invalid_email,
       SUM(canonical*(stage IS NOT NULL AND email IS NOT NULL)) AS report_ready
FROM crm_audit GROUP BY team;

