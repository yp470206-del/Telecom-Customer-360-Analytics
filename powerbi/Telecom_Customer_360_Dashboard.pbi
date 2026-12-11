
{
  "cells": [
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "# Telecom Customer 360\u00b0 \u2014 Python Analytics & Churn Prediction\n",
        "\n",
        "**Purpose:** analyse customer churn, identify high-risk customer groups, and build a simple baseline prediction model.\n",
        "\n",
        "**Before running:** keep this notebook inside the project's `python` folder and keep the original CSV inside the project's `data` folder. Run the cells from top to bottom.\n",
        "\n",
        "This notebook creates a cleaned dataset and saves useful analysis outputs in the project's `outputs` folder.\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 1. Import libraries"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "import pandas as pd\n",
        "import numpy as np\n",
        "import matplotlib.pyplot as plt\n",
        "from pathlib import Path\n",
        "\n",
        "pd.set_option(\"display.max_columns\", None)\n",
        "pd.set_option(\"display.float_format\", lambda x: f\"{x:,.2f}\")\n",
        "\n",
        "print(\"Libraries loaded successfully.\")\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 2. Find and load the dataset"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "# This works when the notebook is saved in Telecom_Customer_Analytics/python\n",
        "PROJECT_DIR = Path.cwd().parent if Path.cwd().name.lower() == \"python\" else Path.cwd()\n",
        "DATA_PATH = PROJECT_DIR / \"data\" / \"Telco-Customer-Churn.csv\"\n",
        "OUTPUT_DIR = PROJECT_DIR / \"outputs\"\n",
        "OUTPUT_DIR.mkdir(exist_ok=True)\n",
        "\n",
        "if not DATA_PATH.exists():\n",
        "    raise FileNotFoundError(\n",
        "        f\"Dataset not found at: {DATA_PATH}\\n\"\n",
        "        \"Check that Telco-Customer-Churn.csv is inside the project's data folder.\"\n",
        "    )\n",
        "\n",
        "df = pd.read_csv(DATA_PATH)\n",
        "print(\"Dataset loaded:\", df.shape)\n",
        "display(df.head())\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 3. Initial data checks"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "print(\"Rows and columns:\", df.shape)\n",
        "print(\"\\nColumn names:\")\n",
        "print(df.columns.tolist())\n",
        "\n",
        "print(\"\\nData types and non-null counts:\")\n",
        "display(df.info())\n",
        "\n",
        "print(\"\\nMissing values:\")\n",
        "display(df.isna().sum().sort_values(ascending=False))\n",
        "\n",
        "print(\"\\nDuplicate customer IDs:\", df[\"customerID\"].duplicated().sum())\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 4. Clean the data"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "# Convert TotalCharges to numeric; blank or invalid entries become missing temporarily.\n",
        "df[\"TotalCharges\"] = pd.to_numeric(df[\"TotalCharges\"], errors=\"coerce\")\n",
        "\n",
        "# The 11 blank TotalCharges records in this dataset have tenure = 0.\n",
        "# Keep those customers and set their accumulated charges to 0.\n",
        "df.loc[df[\"TotalCharges\"].isna() & (df[\"tenure\"] == 0), \"TotalCharges\"] = 0\n",
        "\n",
        "# Remove accidental leading/trailing spaces from text columns.\n",
        "text_cols = df.select_dtypes(include=\"object\").columns\n",
        "for col in text_cols:\n",
        "    df[col] = df[col].str.strip()\n",
        "\n",
        "# Convert SeniorCitizen into a readable category for analysis.\n",
        "df[\"SeniorCitizenLabel\"] = df[\"SeniorCitizen\"].map({0: \"Non-Senior\", 1: \"Senior\"})\n",
        "\n",
        "print(\"Remaining missing values:\")\n",
        "display(df.isna().sum().sort_values(ascending=False).head(10))\n",
        "\n",
        "print(\"Cleaned shape:\", df.shape)\n",
        "display(df.head())\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 5. Overall churn KPIs"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "total_customers = len(df)\n",
        "churned_customers = (df[\"Churn\"] == \"Yes\").sum()\n",
        "retained_customers = (df[\"Churn\"] == \"No\").sum()\n",
        "churn_rate = churned_customers / total_customers * 100\n",
        "\n",
        "kpis = pd.DataFrame({\n",
        "    \"Metric\": [\"Total customers\", \"Churned customers\", \"Retained customers\", \"Churn rate (%)\"],\n",
        "    \"Value\": [total_customers, churned_customers, retained_customers, round(churn_rate, 2)]\n",
        "})\n",
        "display(kpis)\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 6. Churn by important customer segments"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "def churn_summary(column):\n",
        "    result = (\n",
        "        df.groupby(column, dropna=False)\n",
        "          .agg(\n",
        "              total_customers=(\"customerID\", \"count\"),\n",
        "              churned_customers=(\"Churn\", lambda x: (x == \"Yes\").sum())\n",
        "          )\n",
        "          .reset_index()\n",
        "    )\n",
        "    result[\"churn_rate_pct\"] = (\n",
        "        result[\"churned_customers\"] / result[\"total_customers\"] * 100\n",
        "    ).round(2)\n",
        "    return result.sort_values(\"churn_rate_pct\", ascending=False)\n",
        "\n",
        "for col in [\"Contract\", \"tenure\", \"InternetService\", \"PaymentMethod\",\n",
        "            \"SeniorCitizenLabel\", \"gender\", \"PaperlessBilling\"]:\n",
        "    print(f\"\\nChurn by {col}:\")\n",
        "    display(churn_summary(col))\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 7. Visualise churn patterns"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "# Churn rate by contract type\n",
        "contract_summary = churn_summary(\"Contract\")\n",
        "\n",
        "plt.figure(figsize=(8, 5))\n",
        "plt.bar(contract_summary[\"Contract\"], contract_summary[\"churn_rate_pct\"])\n",
        "plt.title(\"Customer Churn Rate by Contract Type\")\n",
        "plt.xlabel(\"Contract type\")\n",
        "plt.ylabel(\"Churn rate (%)\")\n",
        "plt.tight_layout()\n",
        "plt.show()\n",
        "\n",
        "# Customer churn split\n",
        "churn_counts = df[\"Churn\"].value_counts()\n",
        "\n",
        "plt.figure(figsize=(6, 4))\n",
        "plt.bar(churn_counts.index, churn_counts.values)\n",
        "plt.title(\"Customers: Churned vs Retained\")\n",
        "plt.xlabel(\"Churn\")\n",
        "plt.ylabel(\"Number of customers\")\n",
        "plt.tight_layout()\n",
        "plt.show()\n",
        "\n",
        "# Churn rate by tenure bands\n",
        "df[\"TenureGroup\"] = pd.cut(\n",
        "    df[\"tenure\"],\n",
        "    bins=[-1, 12, 24, 48, 72],\n",
        "    labels=[\"0\u201312 months\", \"13\u201324 months\", \"25\u201348 months\", \"49\u201372 months\"]\n",
        ")\n",
        "tenure_summary = churn_summary(\"TenureGroup\")\n",
        "display(tenure_summary)\n",
        "\n",
        "plt.figure(figsize=(8, 5))\n",
        "plt.bar(tenure_summary[\"TenureGroup\"].astype(str), tenure_summary[\"churn_rate_pct\"])\n",
        "plt.title(\"Customer Churn Rate by Tenure Group\")\n",
        "plt.xlabel(\"Tenure group\")\n",
        "plt.ylabel(\"Churn rate (%)\")\n",
        "plt.tight_layout()\n",
        "plt.show()\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 8. Create a customer retention priority list"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "# This is a transparent rule-based shortlist for business review, not a prediction.\n",
        "priority = df.loc[\n",
        "    (df[\"Churn\"] == \"Yes\") |\n",
        "    ((df[\"Churn\"] == \"No\") & (df[\"tenure\"] <= 6) & (df[\"Contract\"] == \"Month-to-month\"))\n",
        "].copy()\n",
        "\n",
        "priority[\"retention_segment\"] = np.select(\n",
        "    [\n",
        "        (priority[\"Churn\"] == \"Yes\") & (priority[\"tenure\"] <= 12),\n",
        "        (priority[\"Churn\"] == \"Yes\") & (priority[\"MonthlyCharges\"] >= 80),\n",
        "        (priority[\"Churn\"] == \"Yes\"),\n",
        "        (priority[\"Churn\"] == \"No\")\n",
        "    ],\n",
        "    [\n",
        "        \"Already churned - recent customer\",\n",
        "        \"Already churned - high monthly charges\",\n",
        "        \"Already churned - other\",\n",
        "        \"At risk - new monthly contract\"\n",
        "    ],\n",
        "    default=\"Review\"\n",
        ")\n",
        "\n",
        "priority_cols = [\n",
        "    \"customerID\", \"tenure\", \"Contract\", \"InternetService\",\n",
        "    \"MonthlyCharges\", \"TotalCharges\", \"Churn\", \"retention_segment\"\n",
        "]\n",
        "priority = priority[priority_cols].sort_values(\n",
        "    [\"Churn\", \"MonthlyCharges\"], ascending=[True, False]\n",
        ")\n",
        "\n",
        "display(priority.head(20))\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 9. Build a baseline churn prediction model"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "We will train a simple logistic regression model. `customerID` is excluded because it is an identifier, not a meaningful customer behaviour feature. This is a baseline model for learning and portfolio demonstration\u2014not a production-ready retention system."
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "from sklearn.model_selection import train_test_split\n",
        "from sklearn.compose import ColumnTransformer\n",
        "from sklearn.preprocessing import OneHotEncoder, StandardScaler\n",
        "from sklearn.pipeline import Pipeline\n",
        "from sklearn.impute import SimpleImputer\n",
        "from sklearn.linear_model import LogisticRegression\n",
        "from sklearn.metrics import (\n",
        "    accuracy_score, precision_score, recall_score, f1_score,\n",
        "    roc_auc_score, classification_report, ConfusionMatrixDisplay\n",
        ")\n",
        "\n",
        "model_df = df.drop(columns=[\"customerID\", \"SeniorCitizenLabel\", \"TenureGroup\"], errors=\"ignore\").copy()\n",
        "model_df[\"Churn\"] = model_df[\"Churn\"].map({\"No\": 0, \"Yes\": 1})\n",
        "\n",
        "X = model_df.drop(columns=[\"Churn\"])\n",
        "y = model_df[\"Churn\"]\n",
        "\n",
        "categorical_features = X.select_dtypes(include=[\"object\", \"category\"]).columns.tolist()\n",
        "numeric_features = X.select_dtypes(include=[\"number\", \"bool\"]).columns.tolist()\n",
        "\n",
        "numeric_pipeline = Pipeline(steps=[\n",
        "    (\"imputer\", SimpleImputer(strategy=\"median\")),\n",
        "    (\"scaler\", StandardScaler())\n",
        "])\n",
        "\n",
        "categorical_pipeline = Pipeline(steps=[\n",
        "    (\"imputer\", SimpleImputer(strategy=\"most_frequent\")),\n",
        "    (\"onehot\", OneHotEncoder(handle_unknown=\"ignore\"))\n",
        "])\n",
        "\n",
        "preprocessor = ColumnTransformer(transformers=[\n",
        "    (\"numeric\", numeric_pipeline, numeric_features),\n",
        "    (\"categorical\", categorical_pipeline, categorical_features)\n",
        "])\n",
        "\n",
        "model = Pipeline(steps=[\n",
        "    (\"preprocessor\", preprocessor),\n",
        "    (\"classifier\", LogisticRegression(max_iter=1000, class_weight=\"balanced\"))\n",
        "])\n",
        "\n",
        "X_train, X_test, y_train, y_test = train_test_split(\n",
        "    X, y, test_size=0.20, random_state=42, stratify=y\n",
        ")\n",
        "\n",
        "model.fit(X_train, y_train)\n",
        "predictions = model.predict(X_test)\n",
        "probabilities = model.predict_proba(X_test)[:, 1]\n",
        "\n",
        "metrics = pd.DataFrame({\n",
        "    \"Metric\": [\"Accuracy\", \"Precision\", \"Recall\", \"F1 score\", \"ROC-AUC\"],\n",
        "    \"Value\": [\n",
        "        accuracy_score(y_test, predictions),\n",
        "        precision_score(y_test, predictions, zero_division=0),\n",
        "        recall_score(y_test, predictions, zero_division=0),\n",
        "        f1_score(y_test, predictions, zero_division=0),\n",
        "        roc_auc_score(y_test, probabilities)\n",
        "    ]\n",
        "})\n",
        "display(metrics)\n",
        "print(classification_report(y_test, predictions, target_names=[\"Retained\", \"Churned\"]))\n",
        "\n",
        "ConfusionMatrixDisplay.from_predictions(\n",
        "    y_test, predictions, display_labels=[\"Retained\", \"Churned\"]\n",
        ")\n",
        "plt.title(\"Churn Model - Confusion Matrix\")\n",
        "plt.tight_layout()\n",
        "plt.show()\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 10. Export project outputs"
      ]
    },
    {
      "cell_type": "code",
      "execution_count": null,
      "metadata": {},
      "outputs": [],
      "source": [
        "# Save cleaned data and analysis tables for later use / Power BI.\n",
        "df.to_csv(OUTPUT_DIR / \"telco_customer_clean.csv\", index=False)\n",
        "kpis.to_csv(OUTPUT_DIR / \"churn_kpis.csv\", index=False)\n",
        "churn_summary(\"Contract\").to_csv(OUTPUT_DIR / \"churn_by_contract.csv\", index=False)\n",
        "churn_summary(\"InternetService\").to_csv(OUTPUT_DIR / \"churn_by_internet_service.csv\", index=False)\n",
        "churn_summary(\"PaymentMethod\").to_csv(OUTPUT_DIR / \"churn_by_payment_method.csv\", index=False)\n",
        "churn_summary(\"TenureGroup\").to_csv(OUTPUT_DIR / \"churn_by_tenure_group.csv\", index=False)\n",
        "priority.to_csv(OUTPUT_DIR / \"retention_priority_customers.csv\", index=False)\n",
        "metrics.to_csv(OUTPUT_DIR / \"model_metrics.csv\", index=False)\n",
        "\n",
        "print(\"Finished. Files saved to:\", OUTPUT_DIR)\n",
        "print(\"Saved files:\")\n",
        "for file in sorted(OUTPUT_DIR.iterdir()):\n",
        "    print(\"-\", file.name)\n"
      ]
    },
    {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        "## 11. Business conclusions \u2014 complete after reviewing your results\n",
        "\n",
        "Use the actual tables and charts above to write your final findings. Focus on:\n",
        "- Which contract type has the highest churn rate?\n",
        "- Which tenure group is most vulnerable?\n",
        "- Which internet service and payment groups show elevated churn?\n",
        "- What customer groups should the business investigate first?\n",
        "- What are the model's recall and ROC-AUC, and what do they mean?\n",
        "\n",
        "**Important:** Do not claim that a segment causes churn. These are observed associations in this dataset. The model is a baseline and should be validated further before any real customer decisions.\n"
      ]
    }
  ],
  "metadata": {
    "kernelspec": {
      "display_name": "Python 3",
      "language": "python",
      "name": "python3"
    },
    "language_info": {
      "name": "python",
      "version": "3"
    }
  },
  "nbformat": 4,
  "nbformat_minor": 5
}
