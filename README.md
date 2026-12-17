# MedVance Diagnostics — B2B MedTech CRM, Power BI & SQL Analytics Portfolio

> **Author:** Baran Sönmez (B.Sc. Biomedical Engineering)  
> **Target Focus:** Business Operations · Sales Operations · CRM & Analytics · Project Coordination (PMO)  
> **Links:** [LinkedIn](https://www.linkedin.com/in/baran-sonmez) · [Salesforce Trailblazer](https://www.salesforce.com/trailblazer/baransonmez)

---

## 1. Business Overview

Small and mid-sized medical device distributors often track capital equipment sales, annual maintenance contracts (AMCs), and preventive calibration schedules across disconnected spreadsheets. This leads to missed contract renewals, reactive breakdown repairs, and limited visibility into channel conversion and fleet downtime.

**MedVance Diagnostics** is an end-to-end **B2B MedTech Operations & Analytics prototype** modeling a simulated European medical device distributor managing **45 installed devices across 15 hospitals and clinics** in **Poland (6), Türkiye (5), and Germany (4)**, standardized in **EUR** as the corporate reporting currency.

This repository brings together all three layers of the prototype:
1. **Operational CRM Layer (Salesforce Developer Edition):** 100% declarative Sales & Service CRM (`5` core objects, `13` custom fields, `2` Validation Rules, Multi-Currency EUR/PLN/TRY, `2` Schedule-Triggered Flows, `9` Reports, `2` Executive Dashboards) — documented in [`docs/Baran_Sonmez_MedTech_CRM_Case_Study.pdf`](docs/Baran_Sonmez_MedTech_CRM_Case_Study.pdf).
2. **Interactive BI Layer (Power BI Desktop):** A 2-page interactive executive dashboard with relational data modeling (`1:*`), core DAX KPI measures, and cross-filtering slicers by country, hospital tier, and device category — [`powerbi/MedVance_Analytics.pbix`](powerbi/MedVance_Analytics.pbix).
3. **Analytical Validation Layer (SQLite / SQL):** Independent KPI cross-checking queries and operational reporting views (`SELECT`, `WHERE`, `JOIN`, `GROUP BY`, `ORDER BY`, `COUNT/SUM/AVG/MIN/MAX`, `CREATE VIEW`) — [`sql/medvance_kpi_validation.sql`](sql/medvance_kpi_validation.sql).

> **Analytical Transparency Note (Synthetic Dataset):**  
> All metrics below come from a deterministic synthetic dataset (`n = 179` relational records, snapshot anchored to `2026-12-03`) designed strictly for B2B CRM/BI architecture and dashboard modeling with **zero real customer or patient PHI data**. Findings are framed as operational hypotheses to test against live production data.

---

## 2. Relational Data Model (`5` Tables, `179` Records)

| Table | Rows | Role & Key Attributes |
| :--- | :---: | :--- |
| **`Accounts`** | 15 | Hospitals & diagnostic clinics across Poland (6), Türkiye (5), Germany (4); `Hospital_Tier__c` (Tier 1–3) |
| **`Contacts`** | 25 | Hospital buying roles (`Decision Maker`, `Technical Evaluator`, `Procurement`) |
| **`Assets`** | 45 | Installed fleet: `20` Patient Monitors, `15` Ultrasounds, `10` Lab Analyzers; warranties, calibration dates, ACV (EUR), CE/MDR flag |
| **`Opportunities`** | 38 | New Device Sales & Maintenance Renewals across pipeline stages, `LeadSource`, and `Loss_Reason__c` |
| **`Cases`** | 56 | `30` Preventive Calibration, `22` Breakdown Repair, `4` Installation tickets with `Downtime_Hours__c` and `Root_Cause__c` |

**Power BI Model Design:** Four active one-to-many (`1:*`) relationships (`Accounts → Opportunities`, `Accounts → Contacts`, `Accounts → Assets`, `Assets → Cases`). Routing `Cases` through `Assets` avoids ambiguous filter paths while maintaining full country and hospital-tier filtering across all service metrics.

![Power BI Relational Data Model](assets/powerbi_data_model.png)

---

## 3. Interactive Power BI Dashboards

### Page 1 — Commercial & Sales Overview
Tracks closed-won revenue (`€679K`), open pipeline (`€319.4K`), win rate (`64.3%`), 90-day renewal exposure (`€60.9K`), stage funnel, new vs. renewal revenue mix, win rate by acquisition channel, and closed-lost reasons by hospital tier — with live **Country** and **Hospital Tier** tile slicers.

![Power BI Commercial and Sales Dashboard](assets/powerbi_commercial_sales.png)

### Page 2 — Biomedical Fleet & Service Health
Tracks total managed fleet (`45` devices), urgent 30-day calibrations (`7`), overall breakdown downtime (`21.7h`), average breakdown downtime by device category, fleet status breakdown, service cases by type & root cause, and an urgent calibration action table — with live **Country** and **Device Category** tile slicers.

![Power BI Biomedical Fleet and Service Dashboard](assets/powerbi_fleet_service.png)

### Core DAX Measures Implemented
* `Closed Won Revenue` — `CALCULATE(SUM(Opportunities[Amount]), Opportunities[StageName] = "Closed Won")`
* `Open Pipeline` — `CALCULATE(SUM(Opportunities[Amount]), Opportunities[StageName] <> "Closed Won", Opportunities[StageName] <> "Closed Lost")`
* `Win Rate %` — `DIVIDE(...)` of Closed Won count over total closed (`Closed Won` + `Closed Lost`) count
* `90-Day Renewal Revenue` — Active `Assets` with `Warranty_End_Date__c` within 90 days of snapshot date (`2026-12-03` to `2027-03-03`)
* `Total Managed Devices` — `COUNTROWS(Assets)`
* `Calibrations Due (30 Days)` — Active `Assets` with `Next_Calibration_Date__c` between `2026-12-03` and `2027-01-02`
* `Avg Breakdown Downtime (h)` — `CALCULATE(AVERAGE('Cases'[Downtime_Hours__c]), 'Cases'[Type] = "Breakdown Repair")`

---

## 4. SQL KPI Validation & Reporting Views

All core commercial and service KPIs were independently validated in **SQLite** using [`sql/medvance_kpi_validation.sql`](sql/medvance_kpi_validation.sql), confirming exact numerical reconciliation across Salesforce, Power BI, and SQL:

| KPI / Metric | Salesforce CRM | Power BI | SQL Validation |
| :--- | :---: | :---: | :---: |
| **Closed Won Revenue (New / Renewal)** | €679,000 (€612K / €67K) | €679K (€612K / €67K) | `679000` (`612000` / `67000`) |
| **Open Pipeline (`10` deals)** | €319,400 | €319.4K | `319400` |
| **Tier 3 Clinic Price Losses** | 5 / 5 (€177,500) | 5 / 5 | `5` deals (`177500`) |
| **90-Day Renewal Revenue (`8` active assets)** | €60,900 | €61K | `60900` (`8` devices) |
| **Avg Breakdown Downtime (Lab / US / PM)** | 37.3h / 12.9h / 3.0h | 37.3 / 12.9 / 3.0 | `37.3` / `12.9` / `3.0` |
| **Urgent Calibrations Due in 30 Days** | 7 devices | 7 devices | `7` rows (`v_urgent_calibrations_30d`) |

**Operational Views Created:**
* `v_urgent_calibrations_30d` — Prioritized 30-day preventive calibration schedule joined with hospital & country metadata.
* `v_fleet_downtime_summary` — Breakdown count, average, minimum, and maximum downtime hours grouped by device category.

![SQL Validation Output Sample](assets/sql_validation_sample.png)

---

## 5. Key Operational Hypotheses (Modeled Signals)

1. **Channel Conversion Asymmetry:** Clinical Demos (`77.8%`), Inbound Web (`75.0%`), and Referrals (`75.0%`) significantly outperform Medical Fairs (`28.6%`) — suggesting reallocation of trade-show budget toward targeted clinical demos.
2. **Tier 3 Clinic Price Sensitivity:** `5` of `6` total price losses occur in Tier 3 Clinics (`100%` of Tier 3 losses, `€177.5K`) — supporting modular leasing or installment-bundled service contracts rather than across-the-board discounting.
3. **Near-Term Renewal Concentration:** `8` active devices expiring within 90 days represent `€60.9K` in ACV — nearly matching full-year won renewal revenue (`€67K`), reinforcing automated T-60 renewal triggers.
4. **Lab Analyzer Downtime Concentration:** Lab Analyzers make up `22%` of the fleet (`10/45`) yet drive `10` of `22` breakdowns averaging `37.3h` downtime (vs. `12.9h` Ultrasound, `3.0h` Patient Monitor) — supporting regional spare-part pre-positioning for optical/reagent sensors.

---

## 6. Repository Structure

```text
medvance-diagnostics-crm-analytics/
├── README.md
├── assets/
│   ├── powerbi_commercial_sales.png
│   ├── powerbi_fleet_service.png
│   ├── powerbi_data_model.png
│   └── sql_validation_sample.png
├── data/
│   ├── 01_accounts.csv
│   ├── 02_contacts.csv
│   ├── 03_assets.csv
│   ├── 04_opportunities.csv
│   └── 05_cases.csv
├── docs/
│   └── MedVance_Diagnostics_CRM_Portfolio.pdf
├── powerbi/
│   └── MedVance_Analytics.pbix
└── sql/
    └── medvance_kpi_validation.sql
```
