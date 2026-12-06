# Emergency Room Analysis | SQL & Tableau

## Project Overview

This healthcare analytics project explores emergency room patient visits, waiting times, patient satisfaction, demographics, and department referrals using SQL and Tableau.

The project combines data exploration, data quality assessment, data transformation, advanced SQL analysis, and interactive dashboard development to support hospital operational performance analysis.

## Interactive Tableau Dashboard

[View Interactive Dashboard on Tableau Public](https://public.tableau.com/app/profile/arabhi.kothamangalath.mana/viz/EmergencyRoomDashboard_17125443327640/Dashboard1)

## Business Objectives

- Analyze emergency room patient visit trends.
- Evaluate patient waiting times.
- Understand patient satisfaction patterns.
- Identify peak patient demand periods.
- Analyze patient demographics.
- Evaluate department referral patterns.
- Identify potential opportunities for operational improvement.

## Tools & Technologies

- SQL
- MySQL
- Tableau
- Tableau Public
- Microsoft Excel
- CSV

## Project Workflow

### 1. Data Extraction and Import

- Export the emergency room dataset from Tableau.
- Create a MySQL database.
- Import the CSV dataset.
- Examine column names and data types.
- Review imported records.

### 2. Data Quality Assessment

- Check for repeated patient IDs.
- Identify missing values.
- Investigate invalid patient ages.
- Review invalid waiting times.
- Examine satisfaction score distributions.
- Validate date formats and categorical values.

### 3. Data Cleaning and Transformation

- Standardize column names.
- Convert text-based dates into MySQL date format.
- Prepare satisfaction scores for numerical analysis.
- Apply data quality filters.
- Create patient age categories.
- Develop a reusable analytical SQL view.
- Exclude direct patient identifiers from the analytical view.

### 4. Exploratory Data Analysis

The SQL script is designed to address 30 analytical business questions across the following areas.

**Key Performance Indicators**

- Total patient visits
- Average patient waiting time
- Average patient satisfaction score
- Minimum and maximum waiting times
- Satisfaction survey response rate
- Administrative flag distribution

**Patient Visit Trends**

- Annual patient visit trends
- Monthly patient visit trends
- Daily patient volume
- Busiest days of the week
- Weekday and weekend comparisons
- Peak patient demand periods

**Patient Demographics**

- Gender distribution
- Age group distribution
- Racial demographic distribution
- Waiting times by gender
- Waiting times by age group

**Department Referral Analysis**

- Patient referral volume by department
- Average ER waiting time by referral department
- Patient satisfaction by department
- Department referral rates

**Waiting Time and Satisfaction Analysis**

- Waiting time distribution
- Percentage of visits within an illustrative waiting time threshold
- Relationship between waiting time and satisfaction
- Satisfaction score distribution
- Monthly waiting time comparisons

### 5. Advanced SQL Analysis

- Month-over-month patient visit growth
- Cumulative monthly patient volume
- Department referral rankings
- Three-period moving average waiting time
- Departmental waiting time comparisons
- Median patient waiting time
- 90th percentile waiting time

### 6. Tableau Dashboard Development

Developed an interactive Tableau dashboard to explore emergency room performance and patient experience.

The dashboard supports exploration of:

- Patient visit trends
- Patient waiting times
- Patient satisfaction
- Patient demographics
- Department referrals
- Hospital operational performance

[Explore the Interactive Tableau Dashboard](https://public.tableau.com/app/profile/arabhi.kothamangalath.mana/viz/EmergencyRoomDashboard_17125443327640/Dashboard1)

## SQL Skills Demonstrated

| SQL Concept | Business Application |
| --- | --- |
| SELECT and WHERE | Data exploration and filtering |
| GROUP BY | Patient segmentation |
| HAVING | Repeated record identification |
| SUM, AVG, COUNT | Healthcare KPI calculations |
| MIN and MAX | Waiting time distribution |
| CASE WHEN | Patient classification |
| STR_TO_DATE | Date transformation |
| TRIM | Data cleaning |
| CAST | Data type conversion |
| CREATE VIEW | Reusable analytical dataset |
| CTEs | Structured analytical queries |
| LAG | Month-over-month growth |
| DENSE_RANK | Department rankings |
| ROW_NUMBER | Median and percentile calculations |
| Window Functions | Moving averages and cumulative visits |
| CROSS JOIN | Departmental performance comparisons |
| NULLIF | Division-by-zero prevention |

## Technical Skills Demonstrated

- Data Extraction
- Data Validation
- Data Cleaning and Transformation
- Exploratory Data Analysis
- Healthcare Analytics
- Operational Analytics
- Statistical Analysis
- Time-Series Analysis
- KPI Development
- Advanced SQL
- Business Intelligence
- Data Visualization
- Interactive Dashboard Development

## Repository Structure

| File | Description |
| --- | --- |
| [Hospital ER.csv](Hospital%20ER.csv) | Emergency room dataset |
| [emergency_room_analysis.sql](emergency_room_analysis.sql) | SQL queries for data quality assessment, transformation, and advanced analysis |
| [Emergency Room Dashboard.twbx](Emergency%20Room%20Dashboard.twbx) | Packaged Tableau dashboard |
| [README.md](README.md) | Project documentation |

## Business Applications

This project supports:

- Hospital operational performance monitoring
- Patient demand analysis
- Resource allocation research
- Waiting time analysis
- Patient experience assessment
- Department referral analysis
- Healthcare business intelligence
- Data-driven decision-making

## How to Reproduce the Analysis

1. Obtain an approved, de-identified version of the dataset.
2. Create a database named emergency_room in MySQL.
3. Import the dataset into a table named emergency_room_data.
4. Verify column names and data types.
5. Open emergency_room_analysis.sql in MySQL Workbench.
6. Validate column references and satisfaction score conversions.
7. Execute and validate the SQL queries section by section.
8. Explore the Tableau dashboard.

Advanced SQL queries require MySQL 8.0 or later.

## Data Quality and Limitations

- SQL column mapping and execution validation are pending.
- Missing satisfaction scores should not be treated as zero.
- Waiting time thresholds are illustrative analytical benchmarks, not verified clinical standards.
- Patient satisfaction and waiting time relationships do not establish causation.
- Administrative flag definitions require confirmation.
- Patient data privacy and redistribution permissions must be verified before public sharing.

## Project Links

- [Interactive Tableau Dashboard](https://public.tableau.com/app/profile/arabhi.kothamangalath.mana/viz/EmergencyRoomDashboard_17125443327640/Dashboard1)
- [GitHub Repository](https://github.com/Aarabhi-K/emergency-room-analysis)
- [SQL Analysis](emergency_room_analysis.sql)

## Author

Arabhi Kothamangalath Mana

Data Analytics | Business Intelligence | SQL | Tableau

[GitHub Profile](https://github.com/Aarabhi-K) | [Tableau Portfolio](https://public.tableau.com/app/profile/arabhi.kothamangalath.mana)
