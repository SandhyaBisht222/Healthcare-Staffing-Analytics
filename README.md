# Healthcare Staffing Analytics

## Project Overview

This project analyzes healthcare staffing operations using MySQL and Power BI to evaluate recruitment performance, client demand, placement conversion, and profitability.

## Business Objectives

- Track recruiter performance through submissions and placements.
- Evaluate client-wise job orders and placement conversion.
- Identify bottlenecks in the recruitment pipeline.
- Analyse revenue, cost, and gross profit from placements.
- Support data-driven decisions to improve staffing operations.

## Tools & Technologies

- MySQL
- Power BI
- DAX
- SQL
- SQL Joins
- Aggregate Functions
- Subqueries & CTEs
- GROUP BY and HAVING
- CASE WHEN
- Data Validation
- DAX Measures

### Dataset Summary

| Entity | Records |
|---|---:|
| Clients | 5 |
| Candidates | 8 |
| Recruiters | 4 |
| Job Orders | 8 |
| Submissions | 12 |
| Interviews | 7 |
| Placements | 3 |

## Power BI Dashboard Pages

### 1. Executive Overview
- Overall submissions and active placements.
- Total revenue and conversion rate.
- Recruiter and client performance overview.

### 2. Recruiter Performance
- Submissions by recruiter.
- Active placements and conversion rates.
- Revenue and gross profit by recruiter.
- Submission status distribution.

### 3. Client & Job Order Analysis
- Client-wise submissions and placements.
- Active job orders by client.
- Client-wise conversion rates.
- Revenue distribution by job title.
- Gross profit by client.

### 4. Revenue & Profitability
- Total revenue, total cost and gross profit.
- Profit margin and average bill rate.
- Revenue versus cost by client.
- Gross profit by client and recruiter.
- Bill rate versus pay rate by placement.

## Dashboard Screenshots

![Executive Overview](images/executive_overview.png)

![Recruiter Performance](images/recruiter_performance.png)

![Client Jobs Analyses](images/client_jobs_analyses.png)

![Revenue Profitability](images/Revenue_Profitability.png)

## Key Business Insights

### Overall Performance
- Total submissions: 12.
- Active placements: 3.
- Overall submission-to-placement conversion rate: 25%.
- Total revenue: $193.
- Total cost: $142.
- Gross profit: $51.
- Overall profit margin: 26.42%.

### Recruiter Performance
- Alex Johnson generated 4 submissions and 2 placements.
- Maria Smith generated 4 submissions and 1 placement.
- Daniel Lee generated 4 submissions but no placements.
- Alex Johnson recorded the highest placement conversion rate among recruiters with placements.

### Client Performance
- Sunrise Medical Center recorded 3 submissions and 2 placements, achieving a 66.67% conversion rate.
- Pioneer Healthcare Group recorded 3 submissions and 1 placement, achieving a 33.33% conversion rate.
- Green Valley Hospital, CarePoint Health and Metro General Hospital had no placements in the available dataset.

### Revenue & Profitability
- Sunrise Medical Center generated $133 revenue and $36 gross profit.
- Pioneer Healthcare Group generated $60 revenue and $15 gross profit.
- Total gross profit across the three active placements was $51.

### Business Recommendations
- Review the recruitment pipeline for submissions that have not converted into placements.
- Investigate the reasons behind unsuccessful submissions and interviews.
- Study the practices associated with higher-converting clients and recruiters.
- Monitor revenue, cost and gross profit to support placement profitability decisions.

### Data Limitation
The project uses a small sample dataset with 12 submissions and 3 active placements. The findings demonstrate analytical methods and reporting capabilities; they should not be treated as statistically representative of an actual staffing business.

## Database Structure

The project uses a relational MySQL database with seven tables:

| Table | Purpose |
|---|---|
| Client | Stores client information |
| Job_Orders | Stores client job requirements |
| Candidates | Stores candidate information |
| Recruiters | Stores recruiter information |
| Submissions | Tracks candidate submissions |
| Interviews | Records interview activity |
| Placements | Stores successful placement and financial details |

### Table Relationships

- Client → Job_Orders (One-to-Many)
- Job_Orders → Submissions (One-to-Many)
- Candidates → Submissions (One-to-Many)
- Recruiters → Submissions (One-to-Many)
- Submissions → Interviews (One-to-Many)
- Submissions → Placements (One-to-One, optional placement record)

## How to Run the Project

### 1. Database Setup
- Install MySQL and open MySQL Workbench.
- Create or select the `Healthcare_Staffing_Analytics` database.
- Execute the SQL scripts in the following order.

### 2. SQL Analysis
1. `01_Data_Exploration.sql` – Database setup, data validation and exploration.
2. `02_Business_Analysis.sql` – Recruitment pipeline, conversion and financial analysis.
3. `03_Pipeline_Bottleneck_Analysis.sql` – Pending submissions and bottleneck analysis.

### 3. Power BI
- Open the Power BI report (`.pbix`).
- Connect to the MySQL database if required.
- Refresh the data.
- Explore the four interactive dashboard pages using the available slicers.

## Project Structure

- `README.md` — Project overview and documentation.
- `SQL/01_Data_Exploration.sql` — Database setup, schema, sample data, validation and initial exploration.
- `SQL/02_Business_Analysis.sql` — Pipeline, conversion, rejection, placements and financial analysis.
- `SQL/03_Pipeline_Bottleneck_Analysis.sql` — Pending submissions and bottleneck analysis.
- `PowerBI/Healthcare_Recruitment_Analytics.pbix` — Interactive Power BI dashboard.
- `Healthcare_Staffing_Analytics_Project_Documentation.docx` — Detailed project documentation.

## Notes

The SQL files are split from the preserved source script. The statements are retained in their original order within each phase. Check the documentation's review notes before treating every query as production-ready.
