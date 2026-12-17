from pathlib import Path
import duckdb
import time

# Localiza a pasta principal do projeto
PROJECT_DIR = Path(__file__).resolve().parent.parent

# Diretóriosconda activate portfolio-dbt
RAW_DIR = PROJECT_DIR / "data" / "raw"
DB_PATH = PROJECT_DIR / "data" / "olist.duckdb"


def load_data():

    start_time = time.time()

    # Verifica se existem arquivos CSV
    csv_files = sorted(RAW_DIR.glob("*.csv"))

    if not csv_files:
        print("ERRO: Nenhum arquivo CSV encontrado.")
        return

    print(f"Arquivos encontrados: {len(csv_files)}")

    # Cria ou acessa o banco DuckDB
    con = duckdb.connect(str(DB_PATH))

    try:
        # Estabelece a camada de dados brutos
        con.execute("CREATE SCHEMA IF NOT EXISTS raw")

        for file in csv_files:

            # Nome da tabela baseado no arquivo
            table_name = file.stem

            print(f"\nCarregando: {table_name}")

            # Cria ou substitui a tabela
            con.execute(
                f"""
                CREATE OR REPLACE TABLE raw.{table_name} AS
                SELECT *
                FROM read_csv(
                    ?,
                    header = true,
                    all_varchar = true
                )
                """,
                [str(file)]
            )

            # Valida a quantidade de registros
            result = con.execute(
                f"SELECT COUNT(*) FROM raw.{table_name}"
            ).fetchone()

            print(f"Registros carregados: {result[0]}")

    finally:
        con.close()

    elapsed = time.time() - start_time

    print("\nIngestão finalizada!")
    print(f"Tempo de execução: {elapsed:.2f} segundos")


if __name__ == "__main__":
    load_data()