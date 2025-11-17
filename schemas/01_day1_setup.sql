------------------------------------------------------------
-- DAY 1 – RAW DATASET SETUP FOR DATA MODELING
-- Course: Data Modeling Masterclass (Retail Analytics)
--
-- Focus today:
--   - Create a new PostgreSQL database for the course
--   - Define RAW (transactional) tables for the use case
--   - Generate large, realistic synthetic data using SQL
--
-- HOW TO USE:
--   1. Connect to the 'postgres' database (or admin DB) in pgAdmin.
--   2. Run the CREATE DATABASE statement (uncomment it first).
--   3. Connect to the new 'retail_analytics' database.
--   4. Run the rest of the script there.
------------------------------------------------------------

------------------------------------------------------------
-- 0. CREATE DATABASE (run in postgres DB, once)
------------------------------------------------------------
-- Uncomment and adjust OWNER if you want.
-- CREATE DATABASE retail_analytics OWNER your_username;

-- After creating, connect to retail_analytics and continue.


------------------------------------------------------------
-- 1. DROP TABLES IF THEY ALREADY EXIST (for re-runs)
------------------------------------------------------------
DROP TABLE IF EXISTS transactions_raw CASCADE;
DROP TABLE IF EXISTS campaigns_raw CASCADE;
DROP TABLE IF EXISTS stores_raw CASCADE;
DROP TABLE IF EXISTS products_raw CASCADE;
DROP TABLE IF EXISTS customers_raw CASCADE;


------------------------------------------------------------
-- 2. CREATE RAW TABLES
------------------------------------------------------------

-- 2.1 Customers – ~50,000 customers
CREATE TABLE customers_raw (
    customer_id      BIGSERIAL PRIMARY KEY,
    first_name       VARCHAR(100) NOT NULL,
    last_name        VARCHAR(100) NOT NULL,
    gender           VARCHAR(10),
    birthdate        DATE,
    email            VARCHAR(255),
    phone_number     VARCHAR(50),
    signup_date      DATE NOT NULL,
    loyalty_status   VARCHAR(20),           -- e.g. 'Bronze', 'Silver', 'Gold', 'Platinum'
    city             VARCHAR(100),
    state            VARCHAR(100),
    country          VARCHAR(100) DEFAULT 'Germany'
);

-- 2.2 Products – ~10,000 products
CREATE TABLE products_raw (
    product_id       BIGSERIAL PRIMARY KEY,
    product_sku      VARCHAR(50) NOT NULL,
    product_name     VARCHAR(255) NOT NULL,
    category         VARCHAR(100) NOT NULL,
    subcategory      VARCHAR(100),
    brand            VARCHAR(100),
    unit_cost        NUMERIC(10,2) NOT NULL,
    unit_price       NUMERIC(10,2) NOT NULL,
    active           BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2.3 Stores – 100 physical/online stores
CREATE TABLE stores_raw (
    store_id         SERIAL PRIMARY KEY,
    store_code       VARCHAR(20) NOT NULL,
    store_name       VARCHAR(200) NOT NULL,
    city             VARCHAR(100),
    state            VARCHAR(100),
    country          VARCHAR(100) DEFAULT 'Germany',
    opening_date     DATE NOT NULL,
    store_type       VARCHAR(50) NOT NULL  -- 'physical' | 'online' | 'outlet'
);

-- 2.4 Campaigns – ~200 marketing campaigns
CREATE TABLE campaigns_raw (
    campaign_id      SERIAL PRIMARY KEY,
    campaign_name    VARCHAR(200) NOT NULL,
    channel          VARCHAR(50) NOT NULL, -- 'email', 'social', 'search', 'tv', ...
    start_date       DATE NOT NULL,
    end_date         DATE NOT NULL,
    budget_eur       NUMERIC(12,2) NOT NULL,
    target_segment   VARCHAR(100)
);

-- 2.5 Transactions – ~500,000 sales rows
CREATE TABLE transactions_raw (
    transaction_id      BIGSERIAL PRIMARY KEY,
    transaction_ts      TIMESTAMPTZ NOT NULL,
    store_id            INT NOT NULL REFERENCES stores_raw(store_id),
    customer_id         BIGINT NOT NULL REFERENCES customers_raw(customer_id),
    product_id          BIGINT NOT NULL REFERENCES products_raw(product_id),
    campaign_id         INT REFERENCES campaigns_raw(campaign_id),
    quantity            INT NOT NULL,
    unit_price_eur      NUMERIC(10,2) NOT NULL,
    discount_eur        NUMERIC(10,2) NOT NULL DEFAULT 0,
    payment_method      VARCHAR(50) NOT NULL,   -- 'card','cash','paypal','klarna',...
    sales_channel       VARCHAR(50) NOT NULL    -- 'online','store','app'
);


------------------------------------------------------------
-- 3. INSERT SYNTHETIC BUT REALISTIC DATA
-- NOTE: These datasets are intentionally large to make
--       the modeling and analytics realistic.
------------------------------------------------------------

------------------------------------------------------------
-- 3.1 Customers (~50k)
------------------------------------------------------------
INSERT INTO customers_raw (
    first_name, last_name, gender, birthdate,
    email, phone_number, signup_date,
    loyalty_status, city, state, country
)
SELECT
    fn.first_name,
    ln.last_name,
    (ARRAY['male','female','other'])[ (floor(random()*3)::int + 1) ] AS gender,
    (DATE '1955-01-01'
        + (floor(random()* (65*365))::int) * INTERVAL '1 day')::date AS birthdate,
    lower(fn.first_name || '.' || ln.last_name || gs || '@example.com') AS email,
    '+49' || (floor(random()*900000000)::bigint + 100000000)::text AS phone_number,
    (CURRENT_DATE - (floor(random()*365*3)::int) * INTERVAL '1 day')::date AS signup_date,
    (ARRAY['Bronze','Silver','Gold','Platinum'])[ (floor(random()*4)::int + 1) ] AS loyalty_status,
    (ARRAY['Berlin','Hamburg','Munich','Cologne','Frankfurt','Stuttgart','Düsseldorf','Leipzig'])[ (floor(random()*8)::int + 1) ] AS city,
    (ARRAY['Berlin','Hamburg','Bavaria','North Rhine-Westphalia','Hesse','Baden-Württemberg'])[ (floor(random()*6)::int + 1) ] AS state,
    'Germany' AS country
FROM generate_series(1, 50000) AS gs
CROSS JOIN LATERAL (
    VALUES
    ('Anna'),('Max'),('Lena'),('Jonas'),('Marie'),('Paul'),
    ('Laura'),('Tim'),('Julia'),('Felix'),('Sarah'),('Tom')
) AS fn(first_name)
CROSS JOIN LATERAL (
    VALUES
    ('Müller'),('Schmidt'),('Schneider'),('Fischer'),
    ('Weber'),('Meyer'),('Wagner'),('Becker'),
    ('Schulz'),('Hoffmann'),('Koch'),('Richter')
) AS ln(last_name)
LIMIT 50000;  -- ensure exactly 50k rows


------------------------------------------------------------
-- 3.2 Products (~10k)
------------------------------------------------------------
INSERT INTO products_raw (
    product_sku, product_name, category, subcategory,
    brand, unit_cost, unit_price, active
)
SELECT
    'SKU-' || to_char(gs, 'FM000000') AS product_sku,
    'Product ' || gs AS product_name,
    cat.category,
    cat.subcategory,
    (ARRAY['UrbanBasics','UrbanPro','CityLine','MetroGoods','CoreHome'])[ (floor(random()*5)::int + 1) ] AS brand,
    ROUND((random()*40 + 1)::numeric, 2) AS unit_cost,
    ROUND((random()*80 + 5)::numeric, 2) AS unit_price,
    (random() > 0.05) AS active
FROM generate_series(1, 10000) AS gs
CROSS JOIN LATERAL (
    SELECT *
    FROM (VALUES
        ('Electronics','Smartphones'),
        ('Electronics','Laptops'),
        ('Electronics','Headphones'),
        ('Home','Kitchen'),
        ('Home','Furniture'),
        ('Fashion','Men'),
        ('Fashion','Women'),
        ('Sports','Outdoor'),
        ('Sports','Fitness'),
        ('Toys','Kids')
    ) AS c(category, subcategory)
    ORDER BY random()
    LIMIT 1
) AS cat;


------------------------------------------------------------
-- 3.3 Stores (100)
------------------------------------------------------------
INSERT INTO stores_raw (
    store_code, store_name, city, state, country, opening_date, store_type
)
SELECT
    'ST-' || to_char(gs, 'FM000') AS store_code,
    'UrbanShop ' || gs AS store_name,
    (ARRAY['Berlin','Hamburg','Munich','Cologne','Frankfurt','Stuttgart','Düsseldorf','Leipzig'])[ (floor(random()*8)::int + 1) ] AS city,
    (ARRAY['Berlin','Hamburg','Bavaria','North Rhine-Westphalia','Hesse','Baden-Württemberg'])[ (floor(random()*6)::int + 1) ] AS state,
    'Germany' AS country,
    (DATE '2015-01-01' + (floor(random()* (9*365))::int) * INTERVAL '1 day')::date AS opening_date,
    (ARRAY['physical','physical','physical','online','outlet'])[ (floor(random()*5)::int + 1) ] AS store_type
FROM generate_series(1, 100) AS gs;


------------------------------------------------------------
-- 3.4 Campaigns (~200)
------------------------------------------------------------
INSERT INTO campaigns_raw (
    campaign_name, channel, start_date, end_date, budget_eur, target_segment
)
SELECT
    'Campaign ' || gs AS campaign_name,
    (ARRAY['email','social','search','tv','radio','display'])[ (floor(random()*6)::int + 1) ] AS channel,
    (CURRENT_DATE - (floor(random()*365*2)::int) * INTERVAL '1 day')::date AS start_date,
    (CURRENT_DATE - (floor(random()*365*2)::int) * INTERVAL '1 day')::date
        + (floor(random()*60)::int * INTERVAL '1 day') AS end_date,
    ROUND((random()*50000 + 5000)::numeric, 2) AS budget_eur,
    (ARRAY['all','new_customers','loyalty_gold_plus','churn_risk','high_spenders'])[ (floor(random()*5)::int + 1) ] AS target_segment
FROM generate_series(1, 200) AS gs;


------------------------------------------------------------
-- 3.5 Transactions (~500k)
------------------------------------------------------------
-- We create ~500,000 transaction rows across ~2 years.
INSERT INTO transactions_raw (
    transaction_ts, store_id, customer_id, product_id,
    campaign_id, quantity, unit_price_eur, discount_eur,
    payment_method, sales_channel
)
SELECT
    -- random timestamp within last 730 days
    (NOW() - (floor(random()*730)::int) * INTERVAL '1 day'
          + (floor(random()*86400)::int) * INTERVAL '1 second') AS transaction_ts,
    (SELECT store_id FROM stores_raw ORDER BY random() LIMIT 1) AS store_id,
    (SELECT customer_id FROM customers_raw ORDER BY random() LIMIT 1) AS customer_id,
    (SELECT product_id FROM products_raw WHERE active IS TRUE ORDER BY random() LIMIT 1) AS product_id,
    CASE WHEN random() < 0.3
         THEN (SELECT campaign_id FROM campaigns_raw ORDER BY random() LIMIT 1)
         ELSE NULL
    END AS campaign_id,
    GREATEST(1, (floor(random()*5)::int + 1)) AS quantity,
    ROUND((random()*80 + 5)::numeric, 2) AS unit_price_eur,
    ROUND((CASE WHEN random() < 0.3 THEN random()*15 ELSE 0 END)::numeric, 2) AS discount_eur,
    (ARRAY['card','cash','paypal','klarna','apple_pay','google_pay'])[ (floor(random()*6)::int + 1) ] AS payment_method,
    (ARRAY['online','store','app'])[ (floor(random()*3)::int + 1) ] AS sales_channel
FROM generate_series(1, 500000) AS gs;


------------------------------------------------------------
-- 4. QUICK DATA QUALITY CHECKS
------------------------------------------------------------

-- 4.1 Row counts
SELECT 'customers_raw'   AS table_name, COUNT(*) AS row_count FROM customers_raw
UNION ALL
SELECT 'products_raw',   COUNT(*) FROM products_raw
UNION ALL
SELECT 'stores_raw',     COUNT(*) FROM stores_raw
UNION ALL
SELECT 'campaigns_raw',  COUNT(*) FROM campaigns_raw
UNION ALL
SELECT 'transactions_raw', COUNT(*) FROM transactions_raw;

-- 4.2 Sample data
SELECT * FROM customers_raw   LIMIT 10;
SELECT * FROM products_raw    LIMIT 10;
SELECT * FROM stores_raw      LIMIT 10;
SELECT * FROM campaigns_raw   LIMIT 10;
SELECT * FROM transactions_raw LIMIT 10;

-- 4.3 Basic referential sanity check on transactions
SELECT
    COUNT(*) AS total_tx,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    COUNT(DISTINCT product_id)  AS distinct_products,
    COUNT(DISTINCT store_id)    AS distinct_stores
FROM transactions_raw;

------------------------------------------------------------
-- END OF DAY 1 – RAW LAYER CREATED
------------------------------------------------------------
