
# Telecom Customer 360° Analytics & Customer Retention Intelligence

**Project author:** Yash Patel
![Power BI Dashboard](Screenshot%202026-12-11%20113315.png)

An end-to-end analytics portfolio project using the IBM Telco Customer Churn sample dataset. The project uses SQL, Python, and Power BI to examine customer churn, compare churn patterns across customer segments, build an exploratory churn-prediction baseline, and prepare customer groups for retention review.

## Project at a glance

| Item | Details |
|---|---|
| Dataset | IBM Telco Customer Churn public sample |
| Dataset size | 7,043 customer records and 21 original columns |
| Database | MySQL |
| Analysis | Python: pandas, NumPy, Matplotlib, scikit-learn |
| Dashboard | Microsoft Power BI |
| Prediction baseline | Logistic Regression |
| Main business question | Which customer segments show higher churn, and where should retention teams investigate first? |

## Business objective

Customer churn can reduce recurring revenue and increase the cost of acquiring replacement customers. This project explores the available customer, service, contract, billing, and tenure information to:

- quantify overall customer churn and retention;
- compare churn rates across contract, tenure, internet-service, and payment-method groups;
- prepare a customer-level list for retention review; and
- evaluate a first-pass machine-learning model that classifies churn.

The analysis identifies associations in the sample data. It does not establish that any particular service or customer characteristic causes churn.

## Tools and technologies

- **MySQL 8+:** data cleaning, validation, aggregation, reusable views, and customer segmentation.
- **Python:** data inspection, cleaning, exploratory analysis, charts, customer-priority rules, and model evaluation.
- **Power BI Desktop:** dashboard visualisation of KPIs, segment churn rates, model metrics, and customer-level retention information.

## Repository structure

The project can be organised as follows:

```text
Telecom_Customer_Analytics/
├── data/
│   └── Telco-Customer-Churn.csv
├── sql/
│   └── Telecom_Customer_360_Master_SQL.sql
├── python/
│   └── Telecom_Customer_360_Python_Analysis.ipynb
├── powerbi/
│   └── Telecom_Customer_360_Dashboard.pbix
├── outputs/
│   ├── churn_kpis.csv
│   ├── churn_by_contract.csv
│   ├── churn_by_internet_service.csv
│   ├── churn_by_payment_method.csv
│   ├── churn_by_tenure_group.csv
│   ├── model_metrics.csv
│   ├── retention_priority_customers.csv
│   └── telco_customer_clean.csv
└── README.md
```

Keep the original dataset in `data/`. The Python notebook writes its generated CSV outputs to `outputs/`.

## Workflow

### 1. Data preparation and SQL analysis

The SQL script uses the imported `telco_churn_raw` table in the `telecom_customer_db` database.

It creates a cleaned table named `telco_churn_clean`. Blank `TotalCharges` values are converted to `0.00`; the raw table is preserved. The script also checks row counts, unique customer IDs, missing values, and churn values.

Reusable views are created for:

- overall churn overview;
- churn by contract;
- churn by tenure group;
- churn by internet service;
- churn by payment method;
- churn by senior-citizen segment;
- churn by gender;
- churn by monthly-charge band; and
- customer retention segments.

### 2. Python exploratory analysis

The notebook:

1. loads the CSV dataset;
2. checks data types, missing values, and duplicate customer IDs;
3. converts `TotalCharges` to numeric and handles the 11 blank values associated with zero-tenure customers;
4. calculates overall churn KPIs;
5. compares churn across contract, tenure, internet-service, payment-method, senior-citizen, gender, and paperless-billing groups;
6. creates visual summaries;
7. creates a rule-based customer list for retention review; and
8. trains and evaluates a baseline Logistic Regression model.

The retention-priority output includes both customers who have already churned (for retrospective review) and active customers on month-to-month contracts with six months or less tenure (for at-risk review). These groups should not be interpreted as a single list of customers who are all still available to retain.

### 3. Power BI dashboard

The Power BI report brings the analysis together in one view. It includes:

- total customer, retained customer, and churn-rate KPI cards;
- model accuracy, precision, recall, and F1-score cards;
- churn-rate comparisons by contract type;
- churn-rate comparisons by tenure group;
- churn-rate comparisons by internet service;
- churn-rate comparisons by payment method; and
- a customer-level retention review table.

## Key results

### Overall customer KPIs

| Metric | Result |
|---|---:|
| Total customers | 7,043 |
| Churned customers | 1,869 |
| Retained customers | 5,174 |
| Overall churn rate | 26.54% |

### Baseline model results

The notebook's displayed evaluation results are:

| Metric | Result |
|---|---:|
| Accuracy | 0.74 |
| Precision | 0.50 |
| Recall | 0.78 |
| F1-score | 0.61 |

The model uses a stratified 80/20 train-test split and Logistic Regression with class balancing. Accuracy alone is not sufficient to judge a churn model. Recall, precision, the confusion matrix, and ROC-AUC should also be considered when reviewing its performance. The notebook calculates ROC-AUC as well.

## How to run the project

### Prerequisites

- MySQL 8+ and MySQL Workbench
- Python 3
- Jupyter Notebook
- Microsoft Power BI Desktop

Install the Python packages used by the notebook:

```bash
python -m pip install pandas numpy matplotlib scikit-learn notebook
```

### Run the SQL script

1. Import the source CSV into MySQL as `telco_churn_raw` in the `telecom_customer_db` database.
2. Open `sql/Telecom_Customer_360_Master_SQL.sql` in MySQL Workbench.
3. Execute the script.
4. Review the data-quality summary and query results.

The script drops and recreates `telco_churn_clean` and its analysis views when rerun. It preserves `telco_churn_raw`.

### Run the Python notebook

1. Keep the notebook in the `python/` folder.
2. Keep `Telco-Customer-Churn.csv` in the `data/` folder.
3. Open the notebook in Jupyter.
4. Run the cells from top to bottom.
5. Check the generated CSV files in `outputs/`.

### Open the Power BI report

Open `powerbi/Telecom_Customer_360_Dashboard.pbix` in Power BI Desktop. If you move the project folder to another location, update any file-source paths if Power BI asks you to do so.

## Business interpretation and possible actions

The analysis can support further investigation into:

- whether month-to-month customers need stronger onboarding or renewal engagement;
- whether early-tenure customers need proactive service check-ins;
- whether service and payment groups with higher observed churn need deeper customer-feedback analysis; and
- which customer cases should be reviewed first by a retention team.

These are investigation areas, not proven causes or guaranteed retention interventions. A business should validate them with customer feedback, service-quality data, campaign tests, and ongoing measurement before implementing a policy.

## Limitations and responsible use

- This is a public sample dataset, not live telecom-company customer data.
- The Logistic Regression model is an exploratory baseline, not a production-ready churn system.
- The model's results depend on the sample, selected features, train-test split, and classification threshold.
- The rule-based retention segments are prioritisation aids for review, not predictions of customer intent.
- Customers already marked as churned should be analysed separately from active at-risk customers.
- No causal conclusions should be drawn from the segment comparisons alone.

## Dataset acknowledgement

This project uses the **IBM Telco Customer Churn** sample dataset.

Source repository: <https://github.com/IBM/telco-customer-churn-on-icp4d>

Please retain the dataset's original attribution and review the source repository's terms before redistributing the raw data.

## Author

**Yash Patel**

This is an individual portfolio project demonstrating practical use of SQL, Python, exploratory data analysis, baseline machine learning, and Power BI for a customer-retention business problem.

## Dashboard Preview
![Power BI Dashboard](Screenshot%202026-12-11%20113315.png)
