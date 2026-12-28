import pandas as pd
import os

# 1. Load raw data (read Postal Code as string so leading zeros aren't dropped)
df = pd.read_csv(
    "D:/projects/data/raw/SampleSuperstore.csv",
    encoding="latin1",
    dtype={"Postal Code": str}
)

print("Raw shape:", df.shape)
print("Missing values:", df.isna().sum().sum())
print("Exact duplicates:", df.duplicated().sum())

# 2. Clean duplicates, whitespace, and Postal Code padding
df = df.drop_duplicates().copy()
df["Postal Code"] = df["Postal Code"].str.strip().str.zfill(5)

text_cols = ["Ship Mode", "Segment", "Country", "City", "State", "Region", "Category", "Sub-Category"]
for col in text_cols:
    df[col] = df[col].str.strip()

# Standardize column names to snake_case for MySQL
df.columns = [c.lower().replace(" ", "_").replace("-", "_") for c in df.columns]

# 3. Engineer analytical columns
df["line_id"] = range(1, len(df) + 1)  # clean surrogate primary key (grain: 1 row per line item)
df["profit_margin_pct"] = (df["profit"] / df["sales"] * 100).round(2)
df["is_loss"] = (df["profit"] < 0).astype(int)
df["discount_bucket"] = pd.cut(
    df["discount"],
    bins=[-0.01, 0.0, 0.20, 0.40, 1.0],
    labels=["0% (No Discount)", "1-20%", "21-40%", ">40% (Heavy)"]
)

# 4. Quick sanity summary
print("\nClean shape:", df.shape)
print("Total Sales: $", round(df["sales"].sum(), 2))
print("Total Profit: $", round(df["profit"].sum(), 2))
print("Overall Profit Margin %:", round(df["profit"].sum() / df["sales"].sum() * 100, 2))
print("Loss-making rows:", df["is_loss"].sum(), f"({round(df['is_loss'].mean()*100, 1)}%)")

# 5. Export clean dataset for MySQL & Power BI
os.makedirs("D:/projects/data/clean", exist_ok=True)
df.to_csv("D:/projects/data/clean/superstore_clean.csv", index=False)
print("\nSaved data/clean/superstore_clean.csv!")