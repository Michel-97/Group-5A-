import sqlite3
import pandas as pd

def connect_to_db():
    """Connect to the portfolio management database"""
    return sqlite3.connect('portfolio_management.db')

def get_client_portfolios(client_id):
    """Get all portfolios for a specific client"""
    conn = connect_to_db()
    query = """
    SELECT p.portfolio_id, p.portfolio_name, p.inception_date,
           c.first_name, c.last_name
    FROM Portfolios p
    JOIN Clients c ON p.client_id = c.client_id
    WHERE p.client_id = ?
    """
    df = pd.read_sql_query(query, conn, params=[client_id])
    conn.close()
    return df

def get_portfolio_transactions(portfolio_id):
    """Get all transactions for a specific portfolio"""
    conn = connect_to_db()
    query = """
    SELECT t.transaction_id, t.transaction_type, t.quantity, 
           t.price_per_share, t.trade_date,
           a.ticker, a.asset_name
    FROM Transactions t
    JOIN Assets a ON t.asset_id = a.asset_id
    WHERE t.portfolio_id = ?
    ORDER BY t.trade_date
    """
    df = pd.read_sql_query(query, conn, params=[portfolio_id])
    conn.close()
    return df

def get_asset_prices(ticker, start_date=None, end_date=None):
    """Get price history for a specific asset"""
    conn = connect_to_db()
    query = """
    SELECT aph.price_date, aph.price, a.ticker, a.asset_name
    FROM AssetPriceHistory aph
    JOIN Assets a ON aph.asset_id = a.asset_id
    WHERE a.ticker = ?
    """
    params = [ticker]
    
    if start_date:
        query += " AND aph.price_date >= ?"
        params.append(start_date)
    if end_date:
        query += " AND aph.price_date <= ?"
        params.append(end_date)
    
    query += " ORDER BY aph.price_date"
    
    df = pd.read_sql_query(query, conn, params=params)
    conn.close()
    return df

# Example usage
if __name__ == "__main__":
    # Get portfolios for client 1
    print("Client 1 Portfolios:")
    print(get_client_portfolios(1))
    
    # Get transactions for portfolio 1
    print("\nPortfolio 1 Transactions:")
    print(get_portfolio_transactions(1))
    
    # Get AAPL price history
    print("\nAAPL Price History (first 10 records):")
    print(get_asset_prices('AAPL').head(10))