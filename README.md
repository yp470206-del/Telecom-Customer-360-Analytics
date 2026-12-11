# Telecom Customer 360° Analytics & Customer Retention Intelligence

**A Data Analytics Portfolio Project by Yash Patel**

An end-to-end telecom customer analytics project focused on understanding customer churn, identifying retention opportunities, and supporting data-driven business decisions using SQL, Python, and Power BI.

---

## 📊 Dashboard Preview

![Telecom Customer 360 Dashboard](Screenshot%202026-12-11%20113315.png)

---

## 🎯 Project Overview

Customer churn is a major challenge for telecom companies because losing existing customers affects revenue and increases customer acquisition costs.

This project analyses customer data to understand churn behaviour, identify high-risk customer segments, and generate insights that can support customer retention strategies.

The project uses SQL for data management, Python for exploratory data analysis and predictive modelling, and Power BI for interactive visualisation.

## 🎯 Project Objectives

- Analyse customer churn patterns and retention trends.
- Identify customer segments with higher churn rates.
- Understand the impact of contracts, tenure, internet services, and payment methods on churn.
- Build a baseline machine learning model to predict customer churn.
- Develop actionable insights to support customer retention decisions.

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| MySQL | Data cleaning, querying and analysis |
| Python | Exploratory data analysis and predictive modelling |
| Pandas & NumPy | Data manipulation |
| Matplotlib | Data visualisation |
| Scikit-learn | Logistic Regression model |
| Power BI | Interactive dashboard and reporting |

## 📁 Project Structure

```text
Telecom-Customer-360-Analytics/
│
├── python/
│   └── Telecom_Customer_360_Python_Analysis.ipynb
│
├── sql/
│   └── Telecom_Customer_360_Master_SQL.sql
│
├── powerbi/
│   └── Telecom_Customer_360_Dashboard.pbix
│
├── output/
│   ├── churn_kpis.csv
│   ├── model_metrics.csv
│   ├── churn_by_contract.csv
│   ├── churn_by_tenure_group.csv
│   ├── churn_by_internet_service.csv
│   ├── churn_by_payment_method.csv
│   └── retention_priority_customers.csv
│
├── Screenshot 2026-12-11 113315.png
│
└── README.md
```

## 📂 Dataset

The project uses the IBM Telco Customer Churn dataset.

- Total customer records: 7,043
- Total variables: 21
- Target variable: Churn

**Dataset source:** [IBM Telco Customer Churn Dataset](https://github.com/IBM/telco-customer-churn-on-icp4d)

## 📈 Key Business Insights

| KPI | Result |
|---|---:|
| Total Customers | 7,043 |
| Churned Customers | 1,869 |
| Retained Customers | 5,174 |
| Overall Churn Rate | 26.54% |

The analysis explores churn across:

- Contract types
- Customer tenure groups
- Internet service categories
- Payment methods
- Customer demographics

These comparisons help identify customer groups that may require closer retention attention.

## 🤖 Predictive Analytics

A Logistic Regression model was developed using Python as a baseline classification model.

**Model Performance:**

| Metric | Result |
|---|---:|
| Accuracy | 74% |
| Precision | 50% |
| Recall | 78% |
| F1 Score | 0.61 |

The model provides a starting point for identifying customers who may be at risk of churn. These results should be interpreted as baseline performance rather than a production-ready prediction system.

## 💡 Business Recommendations

Based on the analysis, telecom companies can consider:

1. **Contract-based retention:** Focus on customers with month-to-month contracts.
2. **Early customer engagement:** Pay attention to customers with shorter tenure.
3. **Payment experience:** Investigate churn patterns associated with different payment methods.
4. **Targeted retention campaigns:** Use customer segments to design relevant offers and engagement strategies.
5. **Data-driven monitoring:** Track churn KPIs regularly through business dashboards.

## ⚙️ Project Workflow

1. **Data Collection:** Obtained the IBM Telco Customer Churn dataset.
2. **Data Cleaning:** Handled missing values and prepared customer records.
3. **SQL Analysis:** Created analytical views and performed customer segmentation.
4. **Python Analysis:** Conducted exploratory data analysis and developed a Logistic Regression baseline model.
5. **Power BI Dashboard:** Developed visualisations to monitor customer churn and retention indicators.
6. **Business Interpretation:** Converted analytical findings into actionable retention recommendations.

## 🚀 How to Explore the Project

- **SQL:** Open the `sql/` folder and explore the master SQL script.
- **Python:** Open the Jupyter notebook in the `python/` folder.
- **Power BI:** Download the `.pbix` file from the `powerbi/` folder and open it using Power BI Desktop.
- **Analysis Outputs:** Explore the CSV files available in the `output/` folder.

To rerun the Python analysis, download the original dataset from the IBM source above and place it in the dataset location expected by the notebook. Install the required Python libraries: `pandas`, `numpy`, `matplotlib`, and `scikit-learn`.

## ⚠️ Limitations

- The Logistic Regression model is a baseline model and can be improved through feature engineering, hyperparameter tuning, and model comparison.
- The analysis is based on a single telecom customer dataset.
- Retention priority segments are analytical recommendations and should be validated before taking customer-level business action.

## 👨‍💻 Author

**Yash Patel**

Data Analytics | SQL | Python | Power BI | Predictive Analytics

---

*This project was developed as a personal portfolio project to demonstrate practical skills in data analytics, business intelligence, and customer retention analysis.*
