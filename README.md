# Credit Risk Analysis

## Project Overview

This project explores client credit risk using a mentor-provided training dataset derived from the [UCI Bank Marketing dataset](https://archive.ics.uci.edu/dataset/222/bank+marketing). It combines SQL-based data management, Python-based exploratory and statistical analysis, logistic regression, and Power BI reporting.

The project also includes a separate analysis of the 2021 Financial Competencies Survey (Encuesta de Competencias Financieras, ECF) conducted by Banco de España. This complementary analysis examines household income, debt payment delays, and expenditure patterns.

The main objective is to investigate how selected client characteristics, particularly account balance and existing loan commitments, are associated with observed credit default, and to demonstrate an end-to-end data analysis workflow.

## Business Questions

The main credit risk analysis addresses three questions:

1. Account balance and credit default: What balance thresholds might indicate a higher risk of default?
2. Risk segmentation: Is low balance associated with higher observed default rates within each debt category?
3. Default classification: To what extent are clients with lower balances at greater risk of credit default, and how should we adjust our credit policies to mitigate this risk?
The analysis also includes weekly portfolio monitoring to track changes in the client base, including new and updated client records.

The complementary ECF survey analysis addresses three separate questions:

1. How is household income associated with reported delays in debt payments?
2. Does the association between household income and payment delays differ across debt categories?
3. How is household income associated with household expenditure exceeding income?

The ECF analysis is independent of the credit risk training dataset and uses different variables and outcome definitions.

## Data Sources

### 1. Training Dataset: UCI Bank Marketing

The project uses a mentor-provided subset derived from the UCI Bank Marketing dataset. The original dataset contains 41,188 records and was created for a bank telemarketing campaign. Its original target variable, 'y', indicates whether a client subscribed to a term deposit.

This project focuses on a different analytical question: the relationship between client characteristics and the 'default' variable, which records whether a client was in credit default.

The main variables used in the analysis include:

- 'age'
- 'job'
- 'marital'
- 'education'
- 'balance'
- 'housing'
- 'loan'
- 'default'

The 'deposit' variable, which represents term-deposit subscription, is retained in the data but excluded from the core credit risk analysis.

Additional features are derived from the loan indicators:

- 'has_debt' — indicates whether a client has a housing or personal loan.
- 'debt_category' — classifies clients according to their housing and personal loan status.

The dataset was provided as a series of weekly CSV files to simulate recurring data updates. These files are used to demonstrate data ingestion, historical snapshot management, and portfolio monitoring. The weekly updates should not be interpreted as genuine longitudinal observations of changes in clients' financial circumstances.

### 2. Financial Competencies Survey (ECF), 2021

The complementary analysis uses data from the 2021 Financial Competencies Survey conducted by Banco de España. The survey results and official documentation are available on the Banco de España website. The microdata used in this project were obtained separately through the Banco de España's data access procedure, which required registration and a formal data request.

The survey contains household-level information, including income categories, debt payment delays, and expenditure patterns. Selected variables are used to investigate associations between household income and financial difficulties.

The survey analysis is separate from the training dataset analysis. In particular, reported delays in debt payments are not equivalent to the 'default' variable in the training dataset.

## Analytical Workflow

The project follows an end-to-end workflow, from data ingestion and validation to analysis and reporting.

### 1. SQL: Data Management and Validation

MySQL is used to create and manage the database, import weekly CSV files, perform data quality checks, prepare analytical tables, and maintain historical snapshots.

The database includes the following main tables:

- 'clients_staging' — temporary table for importing weekly source files.
- 'credit_risk_analysis' — prepared dataset containing the variables required for analysis.
- 'clients_current' — stores the latest known information for each client.
- 'clients_history' — stores full historical snapshots of 'clients_current'.

Each historical snapshot includes all clients known at that point in time. The 'is_observed_in_source' field indicates whether a client was present in the corresponding weekly CSV file:

- '1' — the client was present in the source file.
- '0' — the client was not present in the source file; the latest known information is retained in the snapshot.

SQL views are also used to calculate weekly portfolio indicators and identify new and updated client records.

See 'sql/README.md' for details about the database structure and SQL scripts.

### 2. Python: Exploratory Data Analysis and Statistical Analysis

Python is used to explore the training dataset, assess relationships between variables, identify account balance intervals, and develop logistic regression models.

The analysis includes:

- Data validation and preparation.
- Exploratory data analysis (EDA).
- Univariate and bivariate analysis.
- Statistical significance testing and effect size assessment.
- Optimal Binning to identify account balance intervals.
- Bootstrap analysis to assess the stability of binning boundaries.
- Logistic regression with standard and class-weighted configurations.
- Model evaluation using classification metrics and different probability thresholds.

A separate notebook examines the ECF survey data, focusing on the relationship between household income, debt payment delays, and expenditure exceeding income.

See 'notebooks/README.md' for the notebook descriptions and analysis details.

### 3. Power BI: Dashboard and Reporting

Power BI is used to present the credit risk analysis and monitor portfolio indicators across weekly snapshots.

The dashboard consists of four pages:

1. **Credit Risk Overview** — key portfolio indicators and observed default rate.
2. **Clients Portfolio Dynamics** — changes in the known client base, including new and updated clients.
3. **Balance and Default Analysis** — observed default rates and client distribution across balance segments and debt categories.
4. **Client Segmentation** — observed default rates across employment, education, and marital status groups.

The dashboard uses data prepared in MySQL and DAX measures for calculations.

See 'dashboard/README.md' for details about the dashboard pages, metrics, and definitions.

## Key Findings

### Training Dataset: Credit Risk Analysis

**Account balance and observed default**

Account balance shows a strong association with observed credit default in the training dataset.

Optimal Binning identified a first split at approximately **−0.50 EUR**, which was reproduced in around 85% of bootstrap iterations. This boundary was used to define two exploratory segments:

- **Low Balance:** balance below −0.50 EUR.
- **Higher Balance:** balance equal to or above −0.50 EUR.

The observed default rates were:

| Balance segment | Clients | Default cases | Observed default rate |
|---|---:|---:|---:|
| Low Balance | 688 | 78 | 11.34% |
| Higher Balance | 10,474 | 90 | 0.86% |

The relative risk was approximately **13.19** (95% confidence interval: 9.84–17.69).

Although the Low Balance segment represents approximately 6.16% of all clients, it accounts for 46.43% of observed default cases. At the same time, 88.66% of clients in this segment had no observed default.

These findings suggest that account balance may be a useful preliminary risk indicator. However, the identified threshold is exploratory and should not be treated as a standalone credit decision rule.

**Client segmentation**

The analysis also examined default rates across debt categories and demographic or employment-related segments.

Debt category, personal loan status, and job category showed statistically significant associations with observed default in the exploratory analysis, although some effect sizes were small. No statistically significant associations were found for age, education, marital status, or housing loan status after multiple-testing adjustment.

These results describe associations in the available dataset and do not establish causal relationships.

**Logistic regression**

Two logistic regression configurations were evaluated: standard logistic regression and logistic regression with class weights to account for the low prevalence of observed defaults.

On the test set:

- The standard model, using a probability threshold of 0.015, achieved 88.2% recall and 3.6% precision.
- The class-weighted model, using a threshold of 0.40, achieved 94.1% recall and 3.4% precision.

The class-weighted model identified two additional default cases but also produced 92 additional false positives.

These results illustrate the trade-off between identifying more default cases and increasing the number of clients incorrectly classified as higher risk. The test set contained only 34 default cases, so the results should be interpreted with caution.

### Weekly Portfolio Monitoring

The weekly snapshots show an increase in the known client base:

| Snapshot date | Total clients |
|---|---:|
| 25 May 2026 | 10,642 |
| 1 June 2026 | 10,987 |
| 8 June 2026 | 11,162 |

The corresponding observed default rates were 1.46%, 1.47%, and 1.51%.

Between the first and second snapshots, 345 new client records appeared and 21 existing client records were updated. Between the second and third snapshots, 175 new client records appeared and 22 existing client records were updated.

The first snapshot represents the initial observed client base, rather than new client acquisition during a preceding period.

### ECF Survey: Household Financial Situation

The ECF survey analysis identified associations between household income and reported financial difficulties.

- Reported debt payment delays affected 30.37% of respondents in the lowest income category, compared with 0.96% in the highest income category.
- Expenditure exceeded income for 54.27% of respondents in the lowest income category, compared with 7.32% in the highest income category.
- The analysis found insufficient statistical evidence that the association between income and payment delays differed across debt categories.

These findings relate to self-reported household financial conditions. They should not be interpreted as estimates of bank credit default.

## Repository Structure

```
text
credit-risk-analysis/
│
├── README.md
│
├── data/
│   ├── training/
│   │   ├── 2026-05-25_raw.csv
│   │   ├── 2026-06-01_raw.csv
│   │   ├── 2026-06-08_raw.csv
│   │   └── df_processed.csv
│   │
│   └── realworld/
│       ├── 2026-06-15_raw_ecf_2021.csv.zip
│       └── df_ecf_analysis.csv
│
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_import.sql
│   ├── 03_data_exploration.sql
│   ├── 04_data_quality_checks.sql
│   ├── 05_data_preparation.sql
│   ├── 06_snapshot_history.sql
│   ├── 07_weekly_kpi_analysis.sql
│   └── README.md
│
├── notebooks/
│   ├── 01_data_extraction_and_validation.ipynb
│   ├── 02_eda_training_data.ipynb
│   ├── 03_credit_risk_analysis.ipynb
│   ├── 04_logistic_regression_and_risk_classification.ipynb
│   ├── 05_eda_ecf_survey.ipynb
│   └── README.md
│
├── outputs/
│   ├── datasets/
│   └── figures/
│
├── dashboard/
│   ├── credit_risk_analysis_dashboard.pbix
│   └── dashboard_screenshots/
│
├── reports/
│   └── Credit_Risk_Analysis.pdf
│
└── requirements.txt
```

## Tools and Technologies

- **SQL / MySQL** — database creation, data ingestion, data quality checks, data preparation, historical snapshots, and KPI views.
- **Python** — data processing, exploratory analysis, statistical testing, binning, and machine learning.
- **Python libraries:**
  - Pandas and NumPy — data manipulation and numerical analysis.
  - Scikit-learn — logistic regression and model evaluation.
  - Statsmodels — statistical analysis.
  - Plotly and Seaborn — data visualization.
- **Power BI and DAX** — interactive dashboard development and KPI calculations.
- **Jupyter Notebook** — analytical workflow and documentation.

## How to Run the Project

### Prerequisites

- Python 3.x
- MySQL Server
- Jupyter Notebook or JupyterLab
- Power BI Desktop

### 1. Set Up the Python Environment

Clone the repository and install the required Python packages:

```bash
git clone https://github.com/mariazay/Credit_Risk_Analysis.git
cd credit-risk-analysis

pip install -r requirements.txt
```

### 2. Run the SQL Scripts

Execute the SQL scripts in the following order:

1. '01_database_setup.sql'
2. '02_data_import.sql'
3. '03_data_exploration.sql'
4. '04_data_quality_checks.sql'
5. '05_data_preparation.sql'
6. '06_snapshot_history.sql'
7. '07_weekly_kpi_analysis.sql'

The scripts create the database, import and validate the source data, prepare analytical tables, maintain historical snapshots, and create views for portfolio monitoring.

Refer to 'sql/README.md' for further instructions.

### 3. Run the Jupyter Notebooks

The notebooks are organized as follows:

1. Data extraction and validation.
2. Exploratory analysis of the training dataset.
3. Credit risk analysis and Optimal Binning.
4. Logistic regression and risk classification.
5. Exploratory analysis of the ECF survey.

The first four notebooks form the training dataset analysis workflow. The ECF survey notebook is a separate, complementary analysis.

Refer to 'notebooks/README.md' for details.

### 4. Open the Power BI Dashboard

Open 'dashboard/credit_risk_analysis_dashboard.pbix' in Power BI Desktop.

The dashboard uses the prepared MySQL data and DAX measures. Database connection settings may need to be adjusted for the local environment.

## Limitations and Considerations

- **Training dataset scope:** The project uses a mentor-provided subset of the original UCI Bank Marketing dataset. The selection criteria for this subset are not documented.
- **Target variable:** The original UCI target 'y' refers to term-deposit subscription. The credit risk analysis instead uses the existing 'default' field, which records observed credit default status.
- **Observed status versus future risk:** The 'default' variable does not represent a future default outcome or a probability of default over a defined time horizon.
- **Weekly snapshots:** Weekly CSV files simulate recurring data updates. They do not provide verified longitudinal evidence of changes in clients' financial circumstances.
- **Historical records:** Clients absent from a weekly source file remain in 'clients_current' and in the full historical snapshot. The 'is_observed_in_source' field distinguishes clients present in the source file from those whose latest known information was carried forward.
- **Limited financial information:** The available loan indicators cover housing and personal loans only. The derived 'No Debt' category therefore means that neither of these two loan types is recorded; it does not establish that a client has no other financial obligations.
- **Binning threshold:** The −0.50 EUR balance boundary was selected and evaluated using the same training dataset. Independent validation is required before considering its use in operational credit risk assessment.
- **Model performance:** The low prevalence of observed defaults and the small number of default cases in the test set limit the reliability and generalizability of classification metrics.
- **ECF survey:** The ECF analysis is observational and unweighted. Household income is recorded in ordinal categories, and reported payment delays are self-reported indicators rather than bank default records.
- **Interpretation:** Statistical associations do not establish causality. Neither the training dataset analysis nor the ECF survey analysis should be treated as a validated credit scoring or lending decision system.

## References

Moro, S., Cortez, P., & Rita, P. (2014). *A Data-Driven Approach to the Success of Bank Telemarketing*. Decision Support Systems, 62, 22–31.  
https://doi.org/10.1016/j.dss.2014.03.001

UCI Machine Learning Repository. *Bank Marketing Dataset*.  
https://archive.ics.uci.edu/dataset/222/bank+marketing

Banco de España. (2023). Encuesta de Competencias Financieras 2021. Published 14 November 2023.
https://www.bde.es/wbe/es/publicaciones/analisis-economico-investigacion/encuesta-de-competencias-financieras/encuesta-de-competencias-financieras-2021.html 