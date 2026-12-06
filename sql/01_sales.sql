CREATE VIEW sales_monthly AS
SELECT month, SUM(revenue_cents) AS revenue_cents, SUM(profit_cents) AS profit_cents,
       SUM(orders) AS orders, 1.0*SUM(profit_cents)/NULLIF(SUM(revenue_cents),0) AS margin
FROM sales GROUP BY month;
CREATE VIEW sales_yoy AS
SELECT s.month, s.revenue_cents - p.revenue_cents AS delta_cents,
       1.0*(s.revenue_cents-p.revenue_cents)/NULLIF(p.revenue_cents,0) AS yoy
FROM sales_monthly s JOIN sales_monthly p
ON p.month = strftime('%Y-%m', date(s.month||'-01','-1 year'));
CREATE VIEW sales_drivers AS
SELECT region, product,
       SUM(CASE substr(month,1,4) WHEN '2025' THEN revenue_cents ELSE -revenue_cents END) AS delta_cents
FROM sales WHERE substr(month,1,4) IN ('2024','2025') GROUP BY region,product;

