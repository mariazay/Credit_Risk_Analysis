# Notebooks

This directory contains five Jupyter notebooks covering data extraction and validation, exploratory data analysis, balance segmentation using Optimal Binning, logistic regression for risk classification, and an external survey analysis using the 2021 Financial Competencies Survey (ECF).

The notebooks follow the analytical workflow from preparing and analysing the mentor-provided training dataset to examining complementary evidence from an independent Spanish household survey.

## Dataset and Data Sources

### Original Dataset

This project is based on the **Bank Marketing (with social/economic context)** dataset developed by Sérgio Moro, Paulo Cortez, and Paulo Rita (2014).

The original dataset contains 41,188 records and 20 input attributes. It includes information about bank clients, previous marketing campaign interactions, and social and economic indicators. Its original purpose was to predict whether a client would subscribe to a bank term deposit.

The dataset is publicly available through the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/222/bank+marketing).

The survey results and official documentation are available on the Banco de España website. The microdata used in this project were obtained separately through the Banco de España's data access procedure, which required registration and a formal data request.

**Reference:**

Moro, S., Cortez, P., & Rita, P. (2014). *A Data-Driven Approach to the Success of Bank Telemarketing*. Decision Support Systems, 62, 22–31.  
https://doi.org/10.1016/j.dss.2014.03.001

Banco de España. (2023). Encuesta de Competencias Financieras 2021. Published 14 November 2023.
https://www.bde.es/wbe/es/publicaciones/analisis-economico-investigacion/encuesta-de-competencias-financieras/encuesta-de-competencias-financieras-2021.html

### Educational Dataset and Simulated Data Updates

For the original team assignment, a mentor-provided subset of more than 10,000 records was compiled from the original Bank Marketing dataset. The selection criteria used to create this subset are unknown.

The dataset was delivered in weekly CSV files to simulate a regularly updated business data environment. The files followed a cumulative data delivery model and could include previously available clients, updated records for existing clients, and newly added clients. Client identifiers remained consistent across updates.

The weekly snapshots were used to simulate a recurring data ingestion process. They do not represent genuine longitudinal observations or actual changes in clients' financial circumstances.

Consequently, the dataset used in this project is a curated educational subset derived from the original Bank Marketing dataset, with a simulated data update process. The precise selection criteria and the rules governing the weekly updates are not documented.

The snapshots provide a basis for demonstrating data extraction, validation, database updates, historical snapshot storage, and data preparation for subsequent analysis.

### Project Scope

Although the original dataset was designed for bank telemarketing analysis, this individual project focuses on client financial characteristics and their relationship with observed credit default status.

The analysis uses the following variables:

- **Demographic characteristics:** 'age', 'job', 'marital', 'education'.
- **Financial position:** 'balance' (bank account balance).
- **Existing credit obligations:** 'housing' (housing loan), 'loan' (personal loan).
- **Credit default status:** 'default' (observed credit default status).

The original target variable "y", which indicates whether a client subscribed to a term deposit, is not used in the credit risk analysis. The corresponding 'deposit' field is retained in the prepared dataset but excluded from the core analysis.

Additional variables are derived from the existing credit obligation indicators:

- "has_debt" indicates whether a client has a housing loan, a personal loan, or both.
- 'debt_category' classifies clients into four groups: "No Debt", "Housing Only", "Loan Only", and "Loan + Housing".

In this project, "No Debt" means that a client has neither a housing loan nor a personal loan recorded in the dataset. It does not imply the absence of all possible financial obligations.

The analysis examines the association between account balance, existing credit obligations, and observed default status. It also explores balance thresholds associated with different observed default rates and considers how statistical models can support risk classification.

### Data Limitations

The following limitations should be considered when interpreting the results:

- **Unknown subset selection criteria.** The selection process used to create the mentor-provided dataset is not documented. The resulting sample may not be representative of the original dataset or the wider banking population.
- **Simulated updates.** Weekly snapshots reproduce a data ingestion scenario rather than actual longitudinal client behaviour. Changes between snapshots should not be interpreted as genuine changes in clients' financial circumstances.
- **Observed rather than future default.** The 'default' variable represents an existing credit default status in the available dataset. It does not directly indicate whether a client will default on a future credit obligation.
- **Limited financial information.** The dataset does not provide a complete picture of clients' financial circumstances or all their credit obligations. In particular, 'debt_category' is derived only from housing and personal loan indicators.
- **Limited generalisability.** The findings describe associations within the available educational sample and should not automatically be generalised to the entire banking population.
- **Association does not imply causation.** Statistical relationships identified in the analysis do not establish causal effects or, by themselves, justify operational credit decisions.

## Notebook Overview

The notebooks are organised in the following execution order.

### 01. Data Extraction and Validation

**File:** '01_data_extraction_and_validation.ipynb'

This notebook extracts the prepared client data from the MySQL database and performs initial data validation and preparation.

Main steps:

- Connect to the database and retrieve the latest client snapshot.
- Inspect the dataset structure, data types, and categorical values.
- Clean selected fields and convert data types.
- Identify and assess missing values and duplicate records.
- Validate client identifiers and derived variables.
- Review descriptive statistics and categorical distributions.
- Save the prepared dataset for subsequent analysis.

The notebook also distinguishes analytical variables from technical metadata. For example, 'id', 'snapshot_date', and 'is_observed_in_source' are retained for data management and validation purposes but are not used as model predictors.

### 02. Exploratory Data Analysis

**File:** '02_eda_training_data.ipynb'

This notebook explores the distributions of client characteristics and examines their relationships with observed default status.

The analysis is divided into two parts:

**Univariate analysis**
- Distribution of numerical variables, including age and account balance.
- Distribution of categorical variables, including employment, marital status, education, and credit obligation indicators.
- Assessment of potential outliers and skewed distributions.

**Bivariate analysis**
- Comparison of observed default rates across client groups.
- Analysis of relationships between default status and demographic and financial characteristics.
- Application of Pearson's chi-square tests and Cramér's V for categorical variables.
- Application of the Mann–Whitney U test and rank-biserial correlation for numerical variables.
- Adjustment of p-values for multiple hypothesis testing using the Holm method.

The results help identify variables and client segments that warrant further investigation in the subsequent analysis.

### 03. Credit Risk Analysis

**File:** '03_credit_risk_analysis.ipynb'

This notebook investigates the relationship between account balance and observed credit default status using Optimal Binning.

Main steps:

- Apply Optimal Binning to identify intervals of account balance associated with different observed default rates.
- Compare an unconstrained baseline model with models limited to a maximum of five and four bins.
- Use bootstrap resampling to assess the stability of the identified splitting points.
- Select a balance threshold to distinguish clients with lower and higher account balances.
- Compare observed default rates between these balance segments.
- Examine the relationship within different debt categories using risk ratios, confidence intervals, and Fisher's exact tests.
- Apply Holm correction to account for multiple statistical tests.

The analysis identifies a balance threshold of **−0.50 EUR**:

- **Low Balance:** "balance < -0.50"
- **Higher Balance:** "balance >= -0.50"

This threshold is used to compare observed default rates across client segments. It is an exploratory risk indicator, not a standalone credit approval or rejection rule.

### 04. Logistic Regression and Risk Classification

**File:** '04_logistic_regression_and_risk_classification.ipynb'

This notebook applies logistic regression to examine how selected client characteristics are associated with observed default status and to evaluate alternative risk classification thresholds.

Main steps:

- Prepare numerical and categorical predictors using imputation, standardisation, and one-hot encoding.
- Split the data into training, validation, and test sets using stratified sampling.
- Train two logistic regression models:
  - Standard logistic regression.
  - Logistic regression with balanced class weights.
- Evaluate model performance using accuracy, precision, recall, F1-score, ROC-AUC, and PR-AUC.
- Compare classification thresholds using validation data.
- Select thresholds based on the desired balance between identifying default cases and limiting false positives.
- Refit the models on the combined training and validation data.
- Evaluate the selected thresholds on the held-out test set.
- Examine model coefficients and their bootstrap confidence intervals.

The analysis pays particular attention to class imbalance: clients with an observed default status represent only a small proportion of the dataset. Therefore, accuracy alone is not sufficient to evaluate model performance.

The classification threshold determines how predicted probabilities are converted into binary risk classifications. It is distinct from the account balance threshold identified in the Optimal Binning analysis.

### 05. External Survey Analysis: Financial Competencies Survey (ECF)

**File:** '05_eda_ecf_survey.ipynb'

This notebook analyses data from the **2021 Financial Competencies Survey (Encuesta de Competencias Financieras, ECF)** conducted by the Banco de España.

The purpose is to examine household financial circumstances in Spain and explore whether an independent survey dataset can provide complementary insights relevant to the Credit Risk Analysis project.

The original dataset contains 7,764 respondent records and 429 variables. A subset of questionnaire variables was selected for the analysis, covering sociodemographic characteristics, household income, credit product ownership, financial difficulties, and financial coping strategies. After data cleaning and feature preparation, the analytical dataset contains 7,764 observations and 28 variables.

The notebook is organised into two main parts:

**Exploratory Data Analysis (EDA)**
- Examine the sociodemographic profile of respondents and the distribution of household income.
- Explore household ownership of credit products and debt categories.
- Analyse indicators of financial strain, including reported debt payment delays and situations where household expenditure exceeded income.
- Investigate the financial coping strategies reported by households whose expenditure exceeded their income.

**Comparison with the Training Dataset**

The second part identifies similarities and differences between the ECF survey and the mentor-provided training dataset. It adapts the original business questions to the variables available in the survey and examines three research questions:

1. **Household income and debt payment delays:** Is household gross annual income associated with reported delays in debt payments due to financial difficulties?
2. **Debt categories and income-related differences:** Does the association between household income and reported debt payment delays differ across household debt categories?
3. **Household income and financial strain:** Is household gross annual income associated with situations in which household expenditure exceeds income?

The analysis uses contingency tables, default-rate-style group comparisons adapted to the survey indicators, Pearson's chi-square tests, logistic regression, and effect-size measures where appropriate.

**Important Differences Between the Data Sources**

The ECF survey does not contain direct equivalents of the training dataset's 'balance' and 'default' variables. Therefore:

- 'annual_household_gross_income' represents an ordinal category of annual gross household income, not a bank account balance.
- 'household_debt_payment_delays' captures self-reported household delays in debt payments due to financial difficulties, not an observed bank credit default.
- 'expenditure_exceeded_income' is a separate indicator of household financial strain and should not be treated as equivalent to debt payment delays.
- Household debt categories are based on the credit products identified in the survey and may not cover exactly the same obligations as the training dataset.

The ECF analysis therefore explores related aspects of household financial vulnerability rather than directly replicating the credit default analysis.

**Limitations**

- The analysis uses the available respondent records and does not incorporate survey weights or the survey sampling design. Results should therefore be interpreted as findings for the analysed sample, not automatically as representative estimates for the Spanish population.
- Household income is recorded in ordinal categories with unequal income ranges. It is treated as a categorical variable rather than as a continuous measure with equally spaced values.
- Financial difficulties are self-reported survey indicators and may be subject to reporting and measurement limitations.
- The ECF and training datasets differ in their populations, variable definitions, and data collection methods. Their results should not be compared as if they measured identical indicators.
- The findings are descriptive and exploratory. Statistical associations do not establish causal relationships or measure the probability of future credit default.

## Methodological Considerations

Several distinctions are important when interpreting the notebooks:

- **Balance threshold vs. classification threshold:** The −0.50 EUR balance threshold separates two client segments based on account balance. Logistic regression classification thresholds determine which predicted probabilities are classified as positive default cases. These thresholds serve different purposes.
- **Observed default vs. predicted probability:** The analysis uses the recorded 'default' variable as the outcome. Logistic regression estimates the probability of belonging to the observed default class in this dataset; it does not establish a validated probability of future default.
- **Statistical significance vs. practical relevance:** P-values are interpreted alongside effect sizes, confidence intervals, and the number of observations in each group.
- **Exploratory findings vs. operational decisions:** Identified associations and model results are exploratory. Further validation on independent and representative data would be required before applying them in real credit risk assessment.

## Execution Order and Dependencies

For the intended analytical workflow, run the notebooks in the following order:

1. '01_data_extraction_and_validation.ipynb'
2. '02_eda_training_data.ipynb'
3. '03_credit_risk_analysis.ipynb'
4. '04_logistic_regression_and_risk_classification.ipynb'
5. '05_eda_ecf_survey.ipynb'

The first four notebooks analyse the mentor-provided training dataset. The fifth notebook uses an independent dataset from the 2021 Financial Competencies Survey (ECF) and provides complementary analysis of household financial circumstances in Spain. It is analytically related to the main project but does not depend on the training dataset or its preprocessing pipeline.

The notebooks may depend on the MySQL database, the project's data directory, and files generated during earlier steps. Ensure that the required database tables and input data are available and that the configured paths match the local project environment before execution.