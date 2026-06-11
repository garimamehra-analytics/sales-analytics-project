# ================================================
# FILE: load_data.py
# PROJECT: Sales Analytics
# ================================================

import psycopg2
import pandas as pd

# ---- CONFIG ----
conn = psycopg2.connect(
    host     = "localhost",
    dbname   = "sales_analytics",
    user     = "postgres",
    password = "postgres123", 
    port     = 5432
)
cur = conn.cursor()

# ---- LOAD CSV ----
print("Reading CSV file...")
df = pd.read_csv("sales_analysis.csv", encoding="windows-1252")

# Clean column names — remove spaces, lowercase everything
df.columns = df.columns.str.strip().str.lower().str.replace(" ", "_").str.replace("-", "_")

df['order_date'] = pd.to_datetime(df['order_date'])
df['ship_date']  = pd.to_datetime(df['ship_date'])
print(f"✅ Loaded {len(df)} rows")
print(f"   Columns found: {list(df.columns)}")

# ---- 1. REGIONS ----
print("\nInserting regions...")
regions = df[['region','country','state','city']].drop_duplicates()
for _, r in regions.iterrows():
    cur.execute("""
        INSERT INTO regions (region_name, country, state, city)
        VALUES (%s, %s, %s, %s)
        ON CONFLICT DO NOTHING
    """, (r.region, r.country, r.state, r.city))
conn.commit()
print("✅ Regions done")

region_map = pd.read_sql("SELECT region_id, region_name, city FROM regions", conn)
region_lookup = {
    (row.region_name, row.city): row.region_id
    for _, row in region_map.iterrows()
}

# ---- 2. CUSTOMERS ----
print("Inserting customers...")
customers = df[['customer_id','customer_name','segment','region','city']]\
    .drop_duplicates('customer_id')
for _, c in customers.iterrows():
    rid = region_lookup.get((c.region, c.city))
    cur.execute("""
        INSERT INTO customers (customer_id, customer_name, segment, region_id)
        VALUES (%s, %s, %s, %s)
        ON CONFLICT DO NOTHING
    """, (c.customer_id, c.customer_name, c.segment, rid))
conn.commit()
print("✅ Customers done")

# ---- 3. PRODUCTS ----
print("Inserting products...")
products = df[['product_id','product_name','category','sub_category']]\
    .drop_duplicates('product_id')
for _, p in products.iterrows():
    cur.execute("""
        INSERT INTO products (product_id, product_name, category, sub_category)
        VALUES (%s, %s, %s, %s)
        ON CONFLICT DO NOTHING
    """, (p.product_id, p.product_name[:250], p.category, p.sub_category))
conn.commit()
print("✅ Products done")

# ---- 4. ORDERS ----
print("Inserting orders...")
orders = df[['order_id','customer_id','order_date','ship_date','ship_mode']]\
    .drop_duplicates('order_id')
for _, o in orders.iterrows():
    cur.execute("""
        INSERT INTO orders (order_id, customer_id, order_date, ship_date, ship_mode)
        VALUES (%s, %s, %s, %s, %s)
        ON CONFLICT DO NOTHING
    """, (o.order_id, o.customer_id,
          o.order_date.date(), o.ship_date.date(), o.ship_mode))
conn.commit()
print("✅ Orders done")

# ---- 5. ORDER ITEMS ----
print("Inserting order items...")
for _, row in df.iterrows():
    cur.execute("""
        INSERT INTO order_items (order_id, product_id, sales, quantity, discount, profit)
        VALUES (%s, %s, %s, %s, %s, %s)
    """, (row.order_id, row.product_id,
          float(row.sales), int(row.quantity),
          float(row.discount), float(row.profit)))
conn.commit()
print("✅ Order items done")

cur.close()
conn.close()
print("\n🎉 All data loaded successfully into PostgreSQL!")



