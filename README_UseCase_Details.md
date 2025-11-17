# 🏬 UrbanShop Retail Analytics — Use Case Overview

This use case forms the backbone of the 10‑Day Data Modeling Masterclass.  
You will design a complete **Enterprise Data Warehouse** for a fictional German retail company called **UrbanShop**, operating both physical stores and an online shop.


UrbanShop is a fictional multi-city retailer with e-commerce and physical stores.
This project builds the full data architecture supporting business analytics including:

- Sales reporting

- Inventory trends

- Customer loyalty

- Product performance

- Marketing attribution

---

# 📖 Business Context

UrbanShop operates:

- **100+ physical stores**
- **An online e‑commerce platform**
- **A loyalty program**
- **Seasonal and targeted marketing campaigns**

The company needs analytics around:

- Sales performance  
- Customer insights & loyalty  
- Inventory trends  
- Product profitability  
- Store performance  
- Marketing attribution  

You will build the database that enables all of these insights.

---

# 📊 Raw Datasets (Created on Day 1)

Below are the raw datasets we generate, representing **OLTP-style transaction data**.

---

## **1. customers_raw (≈50,000 rows)**  
Represents registered customers.

**Columns include:**  
- customer_id  
- first_name, last_name  
- gender  
- birthdate  
- email, phone_number  
- signup_date  
- loyalty_status (Bronze / Silver / Gold / Platinum)  
- city, state, country  

---

## **2. products_raw (≈10,000 rows)**  
Retail products sold in stores or online.

**Columns include:**  
- product_id  
- product_sku  
- product_name  
- category / subcategory  
- brand  
- cost, price  
- active flag  

---

## **3. stores_raw (100 rows)**  
Physical and online store locations.

**Columns include:**  
- store_id  
- store_code, store_name  
- city, state, country  
- opening_date  
- store_type (physical / online / outlet)  

---

## **4. campaigns_raw (200 rows)**  
Marketing campaigns across multiple channels.

**Columns include:**  
- campaign_id  
- campaign_name  
- channel (email, social, search, TV, etc.)  
- start_date, end_date  
- budget_eur  
- target_segment  

---

## **5. transactions_raw (≈500,000 rows)**  
Every purchase event across two years.

**Columns include:**  
- transaction_id  
- transaction_ts  
- store_id  
- customer_id  
- product_id  
- campaign_id  
- quantity  
- unit_price_eur  
- discount_eur  
- payment_method  
- sales_channel  

---

# 🎯 Why This Use Case?

This dataset simulates **real corporate retail data** and is large enough to:

- Test data quality checks  
- Build meaningful business insights  
- Optimize queries  
- Practice dimensional modeling  
- Build fact and dimension tables  
- Learn SCD1 & SCD2 concepts  
- Create BI-ready semantic models  

---

# 🧩 Target Dimensional Model (Preview)

You will build the following:

## **Dimensions**
- DimCustomer  
- DimProduct  
- DimStore  
- DimDate  
- DimCampaign  
- DimPaymentMethod  

## **Facts**
- FactSales  
- FactInventory  
- FactCustomerEngagement  

Including:

- Surrogate keys  
- Historical tracking (SCD2)  
- Degenerate dimensions  
- Role-playing dimensions  

---

# 🚀 End Result

At the end of this course, you will have **a fully modeled retail data warehouse**, complete with:

- Conceptual ERD  
- Logical ERD  
- Physical PostgreSQL schema  
- Fact & dimension tables  
- SCD2 implementations  
- BI-ready semantic layer  
- Complete GitHub portfolio  


Business questions we will answer

- Which stores generate the highest revenue?
- Which customers have the highest lifetime value?
- Which products drive profit?
- What categories are growing/declining?
- How effective are marketing campaigns?
- When are peak selling hours?
- Which products are frequently bought together?
- This is industry-grade, production-style data modeling — built step by step.

Let's build UrbanShop’s data warehouse. 💪
