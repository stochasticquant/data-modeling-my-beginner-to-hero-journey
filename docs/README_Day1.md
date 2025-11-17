# 📅 Day 1 – Raw Data Setup & Use Case Introduction

## 🎯 Goal

Day 1 is all about **bootstrapping the environment and data** for the entire 10-day Data Modeling Masterclass.

By the end of today, you will have:

- A new PostgreSQL database: `retail_analytics`
- Five **RAW** tables populated with **large, realistic datasets**:
  - `customers_raw`
  - `products_raw`
  - `stores_raw`
  - `campaigns_raw`
  - `transactions_raw`
- A clear understanding of the **UrbanShop Retail Analytics** use case
- Your Git repository initialized and structured

---

## 🧱 Use Case Recap – UrbanShop Retail

UrbanShop is a fictional retailer with:

- 100+ stores in multiple German cities  
- ~50,000 customers  
- ~10,000 active products  
- ~500,000 sales transactions over ~2 years  
- Multiple marketing campaigns and channels  

We’re building a **full data warehouse/data model** for:

- Sales analytics  
- Customer behavior insights  
- Product performance  
- Store operations  
- Marketing effectiveness  

> Everything you do from Day 2 onwards (conceptual model, logical model, dimensional model) will be based on this RAW data.

---

## 🗂 Repository Structure (after Day 1)

Suggested repo layout:

```text
data-modeling-masterclass/
│
├── schema/
│   └── 01_day1_setup.sql
│
├── docs/
│   ├── README_Course_Overview.md
│   ├── README_UseCase_Details.md
│   └── README_Day1.md   <-- this file
│
└── raw_data/            (optional, for CSV exports later)
```

---

## 🔧 Step-by-Step Instructions

### 1️⃣ Create the Database

1. Open **pgAdmin**.
2. Connect to your PostgreSQL server.
3. Open **Query Tool** on the `postgres` database.
4. In `01_day1_setup.sql`, **uncomment** this line:

```sql
-- CREATE DATABASE retail_analytics OWNER your_username;
```

5. Replace `your_username` with your PostgreSQL login (or omit OWNER if unsure), and run it.

6. Refresh databases in pgAdmin and connect to **`retail_analytics`**.

---

### 2️⃣ Run the Day 1 Script

1. In pgAdmin, with `retail_analytics` selected, open **Query Tool**.
2. Paste or load `01_day1_setup.sql`.
3. Run the script **from the `DROP TABLE` section downwards** (do not run CREATE DATABASE again).
4. This will:
   - Create 5 RAW tables
   - Generate and insert:
     - ~50,000 customers
     - ~10,000 products
     - 100 stores
     - 200 campaigns
     - ~500,000 transactions

> ⏱️ It might take a bit of time to insert 500k rows – this is expected and intentional to give you a realistic dataset for modeling and performance later.

---

### 3️⃣ Validate the Data

At the bottom of the script, you’ll find **quick checks**, for example:

```sql
SELECT 'customers_raw' AS table_name, COUNT(*) AS row_count FROM customers_raw
UNION ALL
SELECT 'products_raw', COUNT(*) FROM products_raw
UNION ALL
SELECT 'stores_raw', COUNT(*) FROM stores_raw
UNION ALL
SELECT 'campaigns_raw', COUNT(*) FROM campaigns_raw
UNION ALL
SELECT 'transactions_raw', COUNT(*) FROM transactions_raw;
```

You should see roughly:

- `customers_raw` ≈ 50,000  
- `products_raw` ≈ 10,000  
- `stores_raw` = 100  
- `campaigns_raw` = 200  
- `transactions_raw` ≈ 500,000  

Use:

```sql
SELECT * FROM transactions_raw LIMIT 10;
```

to inspect sample transactional records.

---

### 4️⃣ Initialize the Git Repository

In your local project folder:

```bash
git init
mkdir -p schema docs
# Save 01_day1_setup.sql into schema/
# Save this README_Day1.md into docs/
git add .
git commit -m "Day 1 - raw data setup for retail analytics data modeling course"
```

---

## 🧠 What You Learned on Day 1

- How to **translate a business use case** into raw tables.
- How to **generate large, realistic synthetic data** using PostgreSQL functions (`generate_series`, `random`, arrays, etc.).
- How to structure a **data modeling project repo** cleanly from day one.
- You now have a solid **RAW layer** that simulates a real-world OLTP source.

From Day 2 onward, you will **model this data** step by step:

- Day 2: conceptual model (entities & relationships)
- Day 3: logical 3NF model
- Day 4: physical implementation
- Day 5–10: dimensional modeling & advanced patterns

---

Next up: **Day 2 – Conceptual Modeling & High-Level ERD** where we’ll identify business entities, relationships, and define the grain of our future facts.  
