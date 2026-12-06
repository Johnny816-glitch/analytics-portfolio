CREATE VIEW funnel_lead AS
WITH trials AS (
  SELECT l.lead_id, MIN(e.event_date) AS trial_date
  FROM leads l JOIN events e ON e.lead_id=l.lead_id AND e.event_type='trial'
  WHERE e.event_date BETWEEN l.signup_date AND date(l.signup_date,'+30 days')
  GROUP BY l.lead_id
), paid AS (
  SELECT l.lead_id, MIN(e.event_date) AS paid_date
  FROM leads l JOIN trials t ON t.lead_id=l.lead_id
  JOIN events e ON e.lead_id=l.lead_id AND e.event_type='paid'
  WHERE e.event_date BETWEEN t.trial_date AND date(l.signup_date,'+30 days')
  GROUP BY l.lead_id
)
SELECT l.lead_id,l.channel,substr(l.signup_date,1,7) AS signup_month,t.trial_date,p.paid_date
FROM leads l LEFT JOIN trials t ON t.lead_id=l.lead_id LEFT JOIN paid p ON p.lead_id=l.lead_id;
CREATE VIEW funnel_summary AS
SELECT channel, COUNT(*) AS signups, COUNT(trial_date) AS trials, COUNT(paid_date) AS paid,
       1.0*COUNT(paid_date)/COUNT(*) AS signup_to_paid
FROM funnel_lead GROUP BY channel;
CREATE VIEW paid_retention AS
WITH offsets(n) AS (VALUES (1),(2)), eligible AS (
 SELECT f.lead_id,f.channel,substr(f.paid_date,1,7) AS cohort,n,
        date(f.paid_date,'start of month','+'||n||' months') AS period_start
 FROM funnel_lead f CROSS JOIN offsets WHERE f.paid_date IS NOT NULL
)
SELECT cohort,channel,n,COUNT(*) AS eligible,
       SUM(EXISTS(SELECT 1 FROM events e WHERE e.lead_id=x.lead_id
          AND e.event_type='active' AND e.event_date>=period_start
          AND e.event_date<date(period_start,'+1 month'))) AS retained
FROM eligible x WHERE date(period_start,'+1 month')<='2025-09-01'
GROUP BY cohort,channel,n;

