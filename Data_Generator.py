import random
import datetime
from datetime import timedelta
import csv
import sqlite3
import os

# Configuration
START_DATE = datetime.date(2021, 1, 1)
END_DATE = datetime.date(2024, 12, 31)
NUM_CLIENTS = 15
NUM_PORTFOLIOS = 20

# =====================================================
# 1. RISK PROFILES DATA
# =====================================================
risk_profiles = [
    (1, 'Conservative', 20, 60, 20),
    (2, 'Moderate', 50, 40, 10),
    (3, 'Aggressive', 80, 15, 5),
    (4, 'Balanced', 40, 40, 20),
    (5, 'Growth', 70, 25, 5)
]

# =====================================================
# 2. ASSET CLASSES
# =====================================================
asset_classes = [
    (1, 'Stock'),
    (2, 'Bond'),
    (3, 'Cash'),
    (4, 'ETF')
]

# =====================================================
# 3. ASSETS (Stocks, Bonds, ETFs)
# =====================================================
assets = [
    (1, 'AAPL', 'Apple Inc.', 1),
    (2, 'MSFT', 'Microsoft Corporation', 1),
    (3, 'GOOGL', 'Alphabet Inc.', 1),
    (4, 'AMZN', 'Amazon.com Inc.', 1),
    (5, 'TSLA', 'Tesla Inc.', 1),
    (6, 'NVDA', 'NVIDIA Corporation', 1),
    (7, 'JPM', 'JPMorgan Chase & Co.', 1),
    (8, 'V', 'Visa Inc.', 1),
    (9, 'TLT', 'iShares 20+ Year Treasury Bond ETF', 2),
    (10, 'AGG', 'iShares Core U.S. Aggregate Bond ETF', 2),
    (11, 'BND', 'Vanguard Total Bond Market ETF', 2),
    (12, 'LQD', 'iShares iBoxx Investment Grade Corporate Bond ETF', 2),
    (13, 'CASH', 'Cash Equivalent', 3),
    (14, 'SPY', 'SPDR S&P 500 ETF Trust', 4),
    (15, 'VTI', 'Vanguard Total Stock Market ETF', 4)
]

# =====================================================
# 4. MARKET INDICES
# =====================================================
market_indices = [
    (1, 'S&P 500', 'SPY'),
    (2, 'NASDAQ Composite', 'QQQ'),
    (3, 'Dow Jones Industrial Average', 'DIA')
]

# =====================================================
# 5. CLIENTS DATA
# =====================================================
first_names = ['John', 'Jane', 'Michael', 'Sarah', 'David', 'Emily', 'Robert', 'Lisa', 
               'William', 'Jennifer', 'James', 'Mary', 'Daniel', 'Patricia', 'Thomas']
last_names = ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 
              'Davis', 'Rodriguez', 'Martinez', 'Hernandez', 'Lopez', 'Wilson', 'Anderson', 'Taylor']

clients = []
for i in range(1, NUM_CLIENTS + 1):
    first = random.choice(first_names)
    last = random.choice(last_names)
    email = f"{first.lower()}.{last.lower()}{i}@example.com"
    risk_profile_id = random.randint(1, 5)
    clients.append((i, first, last, email, risk_profile_id))

# =====================================================
# 6. PORTFOLIOS DATA
# =====================================================
portfolios = []
portfolio_types = ['Retirement', 'Growth', 'Income', 'Taxable', 'IRA']
for i in range(1, NUM_PORTFOLIOS + 1):
    client_id = random.randint(1, NUM_CLIENTS)
    portfolio_name = f"{random.choice(portfolio_types)} Portfolio {i}"
    inception_date = START_DATE + timedelta(days=random.randint(0, 365))
    portfolios.append((i, client_id, portfolio_name, inception_date))

# =====================================================
# 7. ASSET PRICE HISTORY (Daily/Monthly prices)
# =====================================================
def generate_price_history(asset_id, ticker, start_price, volatility):
    """Generate realistic price history with random walk"""
    prices = []
    price_id = asset_id * 10000
    current_price = start_price
    current_date = START_DATE
    
    while current_date <= END_DATE:
        # Random walk with drift
        daily_return = random.gauss(0.0003, volatility)  # Small positive drift
        current_price = current_price * (1 + daily_return)
        
        prices.append((price_id, asset_id, current_date, round(current_price, 4)))
        price_id += 1
        
        # Move to next month (simulate monthly data for efficiency)
        current_date += timedelta(days=30)
    
    return prices

# Starting prices and volatilities for each asset
asset_price_configs = {
    1: (150, 0.02),   # AAPL
    2: (250, 0.018),  # MSFT
    3: (2800, 0.022), # GOOGL
    4: (3300, 0.025), # AMZN
    5: (700, 0.045),  # TSLA - higher volatility
    6: (500, 0.035),  # NVDA
    7: (140, 0.015),  # JPM
    8: (220, 0.014),  # V
    9: (145, 0.008),  # TLT - bonds less volatile
    10: (110, 0.006), # AGG
    11: (85, 0.006),  # BND
    12: (125, 0.007), # LQD
    13: (1, 0),       # CASH - no volatility
    14: (380, 0.012), # SPY
    15: (200, 0.013)  # VTI
}

all_price_history = []
for asset_id, ticker, name, class_id in assets:
    start_price, volatility = asset_price_configs[asset_id]
    all_price_history.extend(generate_price_history(asset_id, ticker, start_price, volatility))

# =====================================================
# 8. INDEX PRICE HISTORY
# =====================================================
index_price_configs = {
    1: (380, 0.012),  # SPY
    2: (320, 0.015),  # QQQ
    3: (340, 0.011)   # DIA
}

all_index_history = []
for index_id, name, ticker in market_indices:
    start_price, volatility = index_price_configs[index_id]
    price_id = index_id * 100000
    current_price = start_price
    current_date = START_DATE
    
    while current_date <= END_DATE:
        daily_return = random.gauss(0.0003, volatility)
        current_price = current_price * (1 + daily_return)
        all_index_history.append((price_id, index_id, current_date, round(current_price, 4)))
        price_id += 1
        current_date += timedelta(days=30)

# =====================================================
# 9. RISK FREE RATES (Monthly)
# =====================================================
risk_free_rates = []
rate_id = 1
current_date = START_DATE
base_rate = 0.02  # 2% starting rate

while current_date <= END_DATE:
    # Simulate gradually changing rates
    rate = base_rate + random.gauss(0, 0.003)
    rate = max(0.001, min(0.05, rate))  # Keep between 0.1% and 5%
    risk_free_rates.append((rate_id, current_date, round(rate, 4)))
    rate_id += 1
    base_rate = rate  # Carry forward for continuity
    current_date += timedelta(days=30)

# =====================================================
# 10. TRANSACTIONS (Buy/Sell trades)
# =====================================================
def generate_transactions():
    """Generate realistic buy and sell transactions for portfolios"""
    transactions = []
    transaction_id = 1
    
    for portfolio_id, client_id, portfolio_name, inception_date in portfolios:
        # Each portfolio gets 10-30 initial buy transactions
        num_initial_buys = random.randint(10, 30)
        
        # Buy phase - initial investments
        for _ in range(num_initial_buys):
            asset_id = random.choice([a[0] for a in assets if a[0] != 13])  # Exclude cash
            trade_date = inception_date + timedelta(days=random.randint(0, 90))
            
            # Find price on or near trade date
            matching_prices = [p for p in all_price_history if p[1] == asset_id and p[2] <= trade_date]
            if matching_prices:
                price_per_share = matching_prices[-1][3]
            else:
                price_per_share = asset_price_configs[asset_id][0]
            
            quantity = random.randint(10, 500)
            
            transactions.append((
                transaction_id,
                portfolio_id,
                asset_id,
                'Buy',
                quantity,
                round(price_per_share, 4),
                trade_date
            ))
            transaction_id += 1
        
        # Sell phase - occasional rebalancing
        num_sells = random.randint(2, 8)
        for _ in range(num_sells):
            asset_id = random.choice([a[0] for a in assets if a[0] != 13])
            trade_date = inception_date + timedelta(days=random.randint(180, 1000))
            
            matching_prices = [p for p in all_price_history if p[1] == asset_id and p[2] <= trade_date]
            if matching_prices:
                price_per_share = matching_prices[-1][3]
            else:
                continue
            
            quantity = random.randint(5, 200)
            
            transactions.append((
                transaction_id,
                portfolio_id,
                asset_id,
                'Sell',
                quantity,
                round(price_per_share, 4),
                trade_date
            ))
            transaction_id += 1
    
    return sorted(transactions, key=lambda x: x[6])  # Sort by date

transactions = generate_transactions()

# =====================================================
# DATABASE INTEGRATION
# =====================================================

def create_database():
    """Create SQLite database and tables from schema"""
    conn = sqlite3.connect('portfolio_management.db')
    
    # Read and execute schema
    with open('DatabaseSchema.sql', 'r') as f:
        schema = f.read()
    
    conn.executescript(schema)
    conn.commit()
    return conn

def insert_data_to_db(conn):
    """Insert all generated data into database"""
    cursor = conn.cursor()
    
    # Insert Risk Profiles
    cursor.executemany('INSERT INTO RiskProfiles VALUES (?,?,?,?,?)', risk_profiles)
    
    # Insert Asset Classes
    cursor.executemany('INSERT INTO AssetClasses VALUES (?,?)', asset_classes)
    
    # Insert Assets
    cursor.executemany('INSERT INTO Assets VALUES (?,?,?,?)', assets)
    
    # Insert Market Indices
    cursor.executemany('INSERT INTO MarketIndices VALUES (?,?,?)', market_indices)
    
    # Insert Clients
    cursor.executemany('INSERT INTO Clients VALUES (?,?,?,?,?)', clients)
    
    # Insert Portfolios
    cursor.executemany('INSERT INTO Portfolios VALUES (?,?,?,?)', portfolios)
    
    # Insert Asset Price History
    cursor.executemany('INSERT INTO AssetPriceHistory VALUES (?,?,?,?)', all_price_history)
    
    # Insert Index Price History
    cursor.executemany('INSERT INTO IndexPriceHistory VALUES (?,?,?,?)', all_index_history)
    
    # Insert Risk Free Rates
    cursor.executemany('INSERT INTO RiskFreeRates VALUES (?,?,?)', risk_free_rates)
    
    # Insert Transactions
    cursor.executemany('INSERT INTO Transactions VALUES (?,?,?,?,?,?,?)', transactions)
    
    conn.commit()
    print("All data inserted successfully!")

def export_to_csv():
    """Export data to CSV files (existing functionality)"""
    # Risk Profiles
    with open('RiskProfiles.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['risk_profile_id', 'profile_name', 'stock_allocation', 'bond_allocation', 'cash_allocation'])
        writer.writerows(risk_profiles)
    
    # Asset Classes
    with open('AssetClass.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['asset_class_id', 'class_name'])
        writer.writerows(asset_classes)
    
    # Assets
    with open('Assets.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['asset_id', 'ticker', 'asset_name', 'asset_class_id'])
        writer.writerows(assets)
    
    # Market Indices
    with open('MarketIndices.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['index_id', 'index_name', 'ticker'])
        writer.writerows(market_indices)
    
    # Clients
    with open('Clients.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['client_id', 'first_name', 'last_name', 'email', 'risk_profile_id'])
        writer.writerows(clients)
    
    # Portfolios
    with open('Portfolios.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['portfolio_id', 'client_id', 'portfolio_name', 'inception_date'])
        writer.writerows(portfolios)
    
    # Asset Price History
    with open('AssetPriceHistory.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['price_id', 'asset_id', 'price_date', 'price'])
        writer.writerows(all_price_history)
    
    # Index Price History
    with open('IndexPriceHistory.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['price_id', 'index_id', 'price_date', 'price'])
        writer.writerows(all_index_history)
    
    # Risk Free Rates
    with open('RiskFreeRates.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['rate_id', 'rate_date', 'rate'])
        writer.writerows(risk_free_rates)
    
    # Transactions
    with open('Transactions.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['transaction_id', 'portfolio_id', 'asset_id', 'transaction_type', 'quantity', 'price_per_share', 'trade_date'])
        writer.writerows(transactions)
    
    print("CSV files exported successfully!")

# =====================================================
# MAIN EXECUTION
# =====================================================
if __name__ == "__main__":
    print("Generating portfolio management data...")
    
    # Create and populate database
    conn = create_database()
    insert_data_to_db(conn)
    conn.close()
    
    # Export to CSV files
    export_to_csv()
    
    print(f"Generated:")
    print(f"- {len(clients)} clients")
    print(f"- {len(portfolios)} portfolios")
    print(f"- {len(transactions)} transactions")
    print(f"- {len(all_price_history)} price records")
    print(f"Database: portfolio_management.db created successfully!")