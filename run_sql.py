
import duckdb

# Connect to DuckDB database
con = duckdb.connect("loan_portfolio.duckdb")
## check.sql sql/06_vintage_analysis.sql,check.sql
# SQL file to execute
sql_file = "check.sql"

try:
    with open(sql_file, "r") as file:
        sql_script = file.read()

    # Split SQL script into individual statements
    statements = [
        statement.strip()
        for statement in sql_script.split(";")
        if statement.strip()
    ]

    # Execute each SQL statement separately
    for i, statement in enumerate(statements, start=1):

        print(f"\n{'=' * 60}")
        print(f"QUERY {i}")
        print("=" * 60)

        

        try:
            result = con.execute(statement)

            # Display output only if the statement returns rows
            if result is not None and result.description is not None:
                df = result.df()
                print("\nRESULT:")
                print(df.to_string(index=False))
            else:
                print("\nStatement executed successfully. No result set.")

        except Exception as error:
            print("\nERROR:", error)
            break

finally:
    # Always close the database connection
    con.close()
    print("\nDatabase connection closed.")
