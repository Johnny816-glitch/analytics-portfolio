# Validation record

| Layer | Result |
| --- | --- |
| SQLite | All three SQL files executed successfully against the included CSVs. Eight views queried. |
| SQL versus dashboard data logic | 249 independent comparisons passed. Coverage included all 24 monthly sales totals and margins, the 12 matched YoY comparisons, 20 regional product contributions, all channel funnel totals, all eligible retention cells, and all team data-quality metrics. |
| Dashboard interaction logic | 16 checks passed using a JavaScript DOM harness. Coverage included project navigation, combined slicers, reset, late-cohort handling, fallback navigation, and zero-denominator output. The deployed dashboards also passed six browser checks covering combined sales filters, resets, Paid Search conversion, late-cohort handling, and the CRM team slicer. The live sales layout was visually reviewed. |
| Power BI | The PBIP package includes three report pages and a self-contained model. Structural and reference checks were run locally. The Power BI Desktop window could not be controlled to verify report opening, refresh, DAX execution, or visual behavior. |
| Resume | Single-column, text-based DOCX and one-page PDF. Checked structure and text order. ATS parsing by an external service was outside the test scope. |

### Control totals

| Metric | Expected |
| --- | ---: |
| 2024 revenue | $3,948,312.10 |
| 2025 revenue | $3,780,353.33 |
| YoY revenue change | -$167,958.77 |
| South / Phone revenue change | -$58,029.37 |
| Signed up / trial / paid | 640 / 420 / 263 |
| Mature month-one activity | 174 / 230 |
| Mature month-two activity | 106 / 194 |
| Raw CRM rows / canonical / ready | 392 / 360 / 297 |

Rates use aggregate numerators and denominators. Currency values in the source and SQL use integer cents. The displayed dashboard currency rounds to whole dollars, while the results above retain cents.

