from pathlib import Path
import duckdb

PROJECT_DIR = Path(__file__).resolve().parent.parent

DB_PATH = PROJECT_DIR / "data" / "olist.duckdb"

if not DB_PATH.exists():
    raise FileNotFoundError(
        f"Banco de dados não encontrado: {DB_PATH}"
    )

con = duckdb.connect(str(DB_PATH), read_only=True)

try:
    print("\n=== TABELAS DISPONÍVEIS ===")

    tables = con.execute("""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'raw'
          AND table_type = 'BASE TABLE'
        ORDER BY table_name
    """).fetchall()

    if not tables:
        raise RuntimeError(
            "Nenhuma tabela encontrada no schema raw."
        )

    for (table_name,) in tables:

        result = con.execute(
            f'SELECT COUNT(*) FROM raw."{table_name}"'
        ).fetchone()

        print(
            f"{table_name}: {result[0]} registros"
        )

    print("\n=== EXEMPLO: PEDIDOS ===")

    resultado = con.execute("""
        SELECT *
        FROM raw.olist_orders_dataset
        LIMIT 5
    """)

    colunas = [coluna[0] for coluna in resultado.description]

    registros = resultado.fetchall()

    for registro in registros:
        print(dict(zip(colunas, registro)))

finally:
    con.close()