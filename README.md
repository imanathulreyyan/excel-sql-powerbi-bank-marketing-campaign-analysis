# 🏦 Bank Marketing Campaign Analysis: Who Says Yes to a Term Deposit?

![Excel](https://img.shields.io/badge/Excel-Cleaning%20%26%20Pivots-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%2012%20Queries-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Campaign%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![Dataset](https://img.shields.io/badge/Data-UCI%20Bank%20Marketing-1E5A8E)

A combined **Excel + SQL + Power BI** project that answers one business question: **which customers say yes when a bank phones them to offer a term deposit, and when and how should the bank call?** The same numbers are produced in every tool, so each stage can be checked against the others.

![Dashboard](powerbi/Bank_Marketing_Dashboard.png)

---

## 🎯 Business Question

A Portuguese bank ran telephone campaigns to sell term deposits. Only about 1 call in 9 ended in a yes, so most calls were wasted. This project finds:

- 👥 Which customer groups (job, age, education) subscribe most often
- 📅 Which months and which contact channel work best
- 🔁 Whether calling the same person again and again pays off
- 📉 Whether the economy (interest rates) changes the answer

---

## 🔑 Key Findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **Only 11.27% say yes** | 4,639 of 41,176 contacts subscribed |
| 2 | **Students and retirees respond most** | Students 31.4%, retired 25.3%; together they are 6.3% of contacts but 15.3% of all yes answers |
| 3 | **Age shows a U-shape** | Under 25: 24.0%, 35-54: about 8.6% to 8.7%, 65+: 47.3% |
| 4 | **A previous success is the strongest signal** | Customers who said yes last time say yes again **65.1%** of the time, against 8.8% for customers never contacted before |
| 5 | **Mobile beats landline** | Cellular 14.7% against telephone 5.2% |
| 6 | **Most calls happen in the worst month** | May holds 13,767 contacts (33% of all) but converts only 6.4% |
| 7 | **Rare months convert best, but on small numbers** | March 50.5%, December 48.9%, September 44.9%, October 43.9%, with only 182 to 717 contacts each |
| 8 | **More calls, lower success** | 1 call: 13.0%, 6 or more calls: 5.5% |
| 9 | **Low interest rates help** | Euribor rounded to 1%: 24.0% (13,212 contacts); rounded to 5%: 4.8% (24,080 contacts) |
| 10 | **Loans make little difference** | Housing and personal loan combinations stay between 10.7% and 11.7% |

**Recommendation:** put calling effort on previous successes, students, retirees and mobile numbers; stop after about three attempts per person; and test whether the high-converting low-volume months can be scaled before moving effort away from May.

---

## 🧰 Tools and Workflow

| Stage | Tool | What was done |
|---|---|---|
| 1️⃣ Clean and explore | **Microsoft Excel** | Semicolon CSV import, duplicate removal, helper columns, seven PivotTables, four charts |
| 2️⃣ Query | **SQL (SQLite, DB Browser)** | 12 queries with `GROUP BY`, `CASE WHEN`, `HAVING`, a CTE and a window function |
| 3️⃣ Visualise | **Power BI Desktop** | One-page campaign dashboard (see Stage 3) |

---

## 📦 Dataset

- **Source:** [Bank Marketing, UCI Machine Learning Repository](https://doi.org/10.24432/C5K306)
- **Licence:** CC BY 4.0
- **File used:** `bank-additional-full.csv` (semicolon separated)
- **Size:** 41,188 rows and 21 columns (20 inputs and the target `y`)
- **Creators:** Sérgio Moro, Paulo Cortez and Paulo Rita

> Moro, S., Rita, P., & Cortez, P. (2014). *Bank Marketing* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5K306

The raw file is not stored in this repository. Download it from the link above.

| Group | Columns |
|---|---|
| Customer | `age, job, marital, education, default, housing, loan` |
| Last contact | `contact, month, day_of_week, duration` |
| Campaign history | `campaign, pdays, previous, poutcome` |
| Economy | `emp.var.rate, cons.price.idx, cons.conf.idx, euribor3m, nr.employed` |
| Target | `y` (did the customer subscribe: yes or no) |

---

## 🧹 Data Cleaning

| Step | Result |
|---|---|
| Raw rows | 41,188 |
| Exact duplicate rows removed | 12 |
| **Clean rows** | **41,176** |
| Subscribed (`y = yes`) | 4,639 (11.27%) |

Decisions:

- **"unknown" is kept as its own category.** It appears in `job` (330), `marital` (80), `education` (1,731), `default` (8,597 before de-duplication), `housing` (990) and `loan` (990). Deleting those rows would remove 10,698 customers and could bias the results. "unknown" is left out only where it would add nothing, such as the loan comparison.
- **`pdays = 999` means "never contacted before"**, not 999 days. It is turned into a `Previously Contacted` Yes/No column and never averaged. 96.3% of customers had not been contacted in an earlier campaign.
- **`duration` is a warning column.** Call length is only known after the call ends, and calls under 1 minute almost never ended in a yes (1 in the whole data) while calls over 5 minutes converted at 27.8%, so it explains the result and cannot be used to choose whom to call. It is shown for context only.
- **Age 17 is the youngest customer**, so the first band is named **Under 25**.

---

## 📊 Stage 1: Excel

File: [`excel/Bank_Marketing.xlsx`](excel/Bank_Marketing.xlsx)

The data is an Excel Table named `Bank`, with these added columns:

| Column | Formula |
|---|---|
| `Subscribed` | `=IF([@y]="yes",1,0)` |
| `Age Group` | `=IFS([@age]<25,"Under 25",[@age]<35,"25-34",[@age]<45,"35-44",[@age]<55,"45-54",[@age]<65,"55-64",TRUE,"65+")` |
| `Previously Contacted` | `=IF([@pdays]=999,"No","Yes")` |
| `Call Length` | `=IFS([@duration]<60,"Under 1 min",[@duration]<180,"1-3 min",[@duration]<300,"3-5 min",TRUE,"5+ min")` |
| `Month No` | `=MATCH([@month],{"mar","apr","may","jun","jul","aug","sep","oct","nov","dec"},0)` |

The average of `Subscribed` in a PivotTable is the **conversion rate**. Seven PivotTables (job, age group, month, previous outcome, contact channel, call length, education) and four charts (job bar, age column, month combo of contacts and rate, previous outcome column) sit on the `Pivots` sheet. The `Summary` sheet holds total contacts, subscribers, conversion rate and the share never contacted before.

---

## 🗄️ Stage 2: SQL

Files: [`sql/queries.sql`](sql/queries.sql) and the 12 result screenshots in [`sql/images/`](sql/images/)

The file starts with a short **data preparation** part: the cleaned table `bank` is made with `SELECT DISTINCT` from the imported `bank_raw`, then `subscribed` and `age_group` helper columns are added with `ALTER TABLE` and `UPDATE`. It is run once. The 12 queries below it are the analysis.

| # | Query | What it answers | Result |
|---|---|---|---|
| 1 | Overall conversion | 41,176 contacts, 4,639 yes, 11.27% | [screenshot](sql/images/q01_overall_conversion.png) |
| 2 | By job | Which jobs say yes most? | [screenshot](sql/images/q02_conversion_by_job.png) |
| 3 | By age group | Is age a factor? | [screenshot](sql/images/q03_conversion_by_age_group.png) |
| 4 | By month | When does the bank succeed? | [screenshot](sql/images/q04_conversion_by_month.png) |
| 5 | By previous outcome | Does past success repeat? | [screenshot](sql/images/q05_previous_campaign_outcome.png) |
| 6 | By contact channel | Mobile or landline? | [screenshot](sql/images/q06_contact_channel.png) |
| 7 | By number of calls | When does calling again stop paying off? | [screenshot](sql/images/q07_calls_to_same_person.png) |
| 8 | Housing loan x personal loan | Do existing loans change the answer? | [screenshot](sql/images/q08_housing_loan_x_personal_loan.png) |
| 9 | Best job x age segments | `HAVING COUNT(*) >= 200` removes tiny groups | [screenshot](sql/images/q09_best_job_x_age_segments.png) |
| 10 | By interest rate | Does the economy matter? | [screenshot](sql/images/q10_interest_rate_euribor.png) |
| 11 | Month ranking | CTE and `RANK() OVER` | [screenshot](sql/images/q11_month_ranking.png) |
| 12 | New vs earlier-contacted customers | 3.7% were contacted before: 63.8% said yes against 9.3% of new customers | [screenshot](sql/images/q12_new_vs_returning_customers.png) |

```sql
SELECT job, COUNT(*) AS contacts, SUM(subscribed) AS yes_count,
       ROUND(100.0 * AVG(subscribed), 1) AS rate
FROM bank
GROUP BY job
ORDER BY rate DESC;
```

### 📈 Conversion by job

| Job | Contacts | Yes | Rate |
|---|---|---|---|
| Student | 875 | 275 | 31.4% |
| Retired | 1,718 | 434 | 25.3% |
| Unemployed | 1,014 | 144 | 14.2% |
| Admin. | 10,419 | 1,351 | 13.0% |
| Management | 2,924 | 328 | 11.2% |
| Technician | 6,739 | 730 | 10.8% |
| Self-employed | 1,421 | 149 | 10.5% |
| Housemaid | 1,060 | 106 | 10.0% |
| Entrepreneur | 1,456 | 124 | 8.5% |
| Services | 3,967 | 323 | 8.1% |
| Blue-collar | 9,253 | 638 | 6.9% |

(330 contacts with job "unknown" convert at 11.2% and are left out of this table.)

---

## 📉 Stage 3: Power BI

Files: [`powerbi/Bank_Marketing.pbix`](powerbi/Bank_Marketing.pbix), [`powerbi/Bank_Marketing_Dashboard.pdf`](powerbi/Bank_Marketing_Dashboard.pdf), [`powerbi/Bank_Marketing_Dashboard.png`](powerbi/Bank_Marketing_Dashboard.png) and the canvas image [`powerbi/Bank_Dashboard_Background.png`](powerbi/Bank_Dashboard_Background.png)

A one-page dashboard (1920 x 1080) built on the cleaned `Bank` table (41,176 rows). The data is loaded with a semicolon delimiter and de-duplicated in Power Query (`Remove Duplicates`), which gives the same row count as Excel and SQL.

- **4 KPI cards:** total contacts, subscribers, overall conversion (with "1 in 9 say yes") and best segment (retired, age 65+, 47.2%, n = 559)
- **8 visuals:** conversion rate by job, by age group, volume against conversion by month, returning against new customers, previous campaign outcome (a donut of where the yes answers come from), contact channel, calls to the same person and Euribor 3-month rate
- **4 slicers:** job, age group, contact and month
- **Key Insights** strip with five findings
- Bars at or above the 11.27% overall average are purple, bars below it are grey-blue, so the comparison is visible at a glance

### 🧮 Calculated columns

```dax
Subscribed = IF(Bank[y] = "yes", 1, 0)

Age Group = SWITCH(TRUE(), Bank[age]<25,"Under 25", Bank[age]<35,"25-34", Bank[age]<45,"35-44",
  Bank[age]<55,"45-54", Bank[age]<65,"55-64", "65+")

Age Order = SWITCH(TRUE(), Bank[age]<25,1, Bank[age]<35,2, Bank[age]<45,3, Bank[age]<55,4, Bank[age]<65,5, 6)

Month Label = UPPER(LEFT(Bank[month], 1)) & MID(Bank[month], 2, 2)

Month Order = SWITCH(Bank[month],"mar",3,"apr",4,"may",5,"jun",6,"jul",7,"aug",8,"sep",9,"oct",10,"nov",11,12)

Call Group = SWITCH(TRUE(), Bank[campaign]=1,"1 call", Bank[campaign]=2,"2 calls",
  Bank[campaign]=3,"3 calls", Bank[campaign]<=5,"4-5 calls", "6+ calls")

Call Order = SWITCH(TRUE(), Bank[campaign]=1,1, Bank[campaign]=2,2, Bank[campaign]=3,3, Bank[campaign]<=5,4, 5)

Contact History = IF(Bank[pdays] = 999, "New customer", "Previously contacted")

Euribor Band = ROUND(Bank[euribor3m], 0)
```

`Age Group`, `Month Label` and `Call Group` are sorted with their `Order` columns (Column tools, Sort by column). `Month Label` is used on the charts instead of `month` because sorting `month` by a column built from `month` itself causes a circular dependency.

### 🧮 DAX measures

```dax
Contacts = COUNTROWS(Bank)
Subscribers = SUM(Bank[Subscribed])
Conversion Rate = DIVIDE([Subscribers], [Contacts])
Overall Rate = CALCULATE([Conversion Rate], ALL(Bank))
Returning Rate = CALCULATE([Conversion Rate], Bank[Contact History] = "Previously contacted")
New Rate = CALCULATE([Conversion Rate], Bank[Contact History] = "New customer")
Returning Multiple = DIVIDE([Returning Rate], [New Rate])
Returning Share = DIVIDE(CALCULATE([Contacts], Bank[Contact History] = "Previously contacted"), [Contacts])
One In N = "1 in " & ROUND(DIVIDE(1, [Conversion Rate]), 0) & " say yes"

Best Segment Rate = MAXX(FILTER(SUMMARIZE(Bank, Bank[job], Bank[Age Group],
    "n", [Contacts], "r", [Conversion Rate]), [n] >= 200), [r])

Best Segment Label =
VAR t = FILTER(SUMMARIZE(Bank, Bank[job], Bank[Age Group],
    "n", [Contacts], "r", [Conversion Rate]), [n] >= 200)
VAR top1 = TOPN(1, t, [r], DESC)
RETURN MAXX(top1, Bank[job] & ", age " & Bank[Age Group] & " (n = " & FORMAT([n], "#,##0") & ")")
```

The best segment only considers groups with at least 200 contacts, so a tiny group cannot win by chance.

---

## 🗂️ Repository Structure

```
excel-sql-powerbi-bank-marketing-campaign-analysis/
├── README.md
├── .gitignore
├── excel/
│   └── Bank_Marketing.xlsx
├── sql/
│   ├── queries.sql
│   └── images/            (12 query result screenshots)
├── data/                  (raw CSV is not stored, see Dataset)
└── powerbi/
    ├── Bank_Marketing.pbix
    ├── Bank_Marketing_Dashboard.pdf
    ├── Bank_Marketing_Dashboard.png
    └── Bank_Dashboard_Background.png
```

## ▶️ How to Reproduce

1. Download `bank-additional-full.csv` from the UCI link above.
2. **Excel:** Data, From Text/CSV, delimiter **Semicolon**; convert to a Table named `Bank`; remove duplicates; add the helper columns above.
3. **SQL:** in DB Browser for SQLite, import the CSV as `bank_raw` (separator `;`, first line as column names), run the data preparation part of `sql/queries.sql` once, then the 12 queries one by one.
4. **Power BI:** open the `.pbix`, or load the CSV (semicolon delimiter), remove duplicates in Power Query, add the columns and measures above, and set `powerbi/Bank_Dashboard_Background.png` as the canvas background (1920 x 1080).

---

## ⚠️ Limitations

- Conversion rate here is the share of contacts that said yes; there is no data on cost per call or deposit size, so "best" means highest yes rate, not highest profit.
- The data covers a Portuguese bank between 2008 and 2010, a period of financial crisis, so results may not hold in other markets or years.
- Months with few contacts (March, September, October, December) show very high rates on small numbers and need testing before they are acted on.
- This is a descriptive analysis. It shows which groups say yes more often, not why they do.
- `duration` is known only after a call, so it is not used to decide whom to call.
- The Euribor rate-3 bar rests on only 5 contacts and should not be read as a trend.

---

## 👩‍💻 Author

**Imanathul Reyyan**
BSc Applied Data Analytics, University of Colombo

🔗 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan) · 🌐 [Portfolio](https://imanathulreyyan.github.io)

*Data: Bank Marketing, UCI Machine Learning Repository (CC BY 4.0), by Moro, Cortez and Rita.*
