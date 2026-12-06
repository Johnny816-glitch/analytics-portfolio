# Johnny Ray Westwood | Analytics portfolio

[Open the live portfolio](https://johnny816-glitch.github.io/analytics-portfolio/). Three interactive case studies for junior Data Analyst and BI Analyst roles. [Open the dashboard](index.html) from the extracted folder in any modern browser. It works offline. The portfolio also includes [native Power BI report](power-bi/Analytics_Portfolio.pbix) and [editable Power BI project](power-bi/Analytics_Portfolio.pbip) with three report pages, source CSVs, SQLite queries, and test code.

## Sales performance and revenue drivers

**Decision.** Where did net revenue decline and what should the sales team investigate?

**Finding.** Net revenue fell from $3,948,312.10 in 2024 to $3,780,353.33 in 2025, a $167,958.77 or 4.3% decline. South / Phone accounted for $58,029.37 of negative contribution, approximately 34.5% of the overall net decline. Profit also fell from $1,025,774.87 to $956,775.42. Review volume, realized revenue per order, and discounts before assigning a cause.

**Method.** Reused the 1,361 simulated aggregate records from the supplied Sales_Interactive_Prototype.html. Grain is one month �� region �� channel �� product, with some combinations absent. Currency is USD, stored in integer cents. Profit margin is sum of profit divided by sum of revenue. The dashboard order KPI sums the supplied order counts at the displayed grain. The source supplies no order IDs for distinct-order auditing. Prior-year comparisons pair matching calendar months. Regional product contributions add to the total year-over-year change across the same scope.

## Acquisition funnel and paid retention

**Decision.** Where are prospects dropping out, and which acquisition channels should be investigated?

**Finding.** Of 640 signups, 420 reached trial and 263 paid within the funnel window, a 41.1% overall signup-to-paid conversion rate. Paid Search converted 45 of 216 signups (20.8%) versus 120 of 208 (57.7%) for Referral. Investigate Paid Search landing-page intent and the trial experience. Acquisition spend and attribution history would be required for a budget decision. Among mature paid cohorts, 174 of 230 customers were active in month one (75.7%) and 106 of 194 in month two (54.6%). The eligible cohorts differ between offsets.

**Method.** Deterministic simulated lead and event records. Each lead has one signup. A qualifying paid event follows an eligible trial, both within 30 days of signup. Paid retention counts any qualifying activity in the exact calendar month after first payment. Data through August 2025. Partial or future periods are excluded from the denominator. The HTML table groups by paid month. The Power BI retention chart labels its grouping by signup month.

## CRM data quality

**Decision.** Which records can be used for pipeline reporting and what remediation is needed?

**Finding.** Deduplicating 392 raw rows produced 360 canonical leads. Of these, 297 (82.5%) had both a valid stage and a valid simulated email. The other 63 require remediation. There were 44 email issues and 21 stage issues, with two records failing both checks.

**Method.** Deterministic simulated CRM export with intentionally dirty records. Keep the most recent updated date per lead, breaking ties using the largest row ID. Normalize stages and emails with case folding and whitespace trimming. The synthetic email check requires a local part and the example.test suffix. Missing or invalid fields stay visible in the audit. The latest-record rule can retain a newer invalid value, which is deliberately flagged for review.

## Files and validation

- `data/` contains four source CSVs. The two funnel files join on lead_id.
- `sql/` contains runnable SQLite views and `qa/Run-Sql.ps1` runs them against the included CSVs using Windows SQLite.
- `qa/test-dashboard.js` runs the dashboard logic and simulated UI events under Node.js.
- `power-bi/` contains the Power BI project, report definition, DAX measures, and embedded Power Query tables. Keep the project folders together.
- See [validation results](qa/VALIDATION.md) for what was exercised.

**Disclosure.** All three cases use simulated data. The sales case reuses the simulated data in the supplied prototype. The other cases use newly generated simulated records, including reserved example.test addresses. AI assisted with data generation, analysis implementation, dashboard and report design, documentation, and validation. These are portfolio case studies.

