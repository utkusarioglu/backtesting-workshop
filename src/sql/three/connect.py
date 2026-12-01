#!/opt/conda/envs/econ/bin/python

from src.sql.three.common import pg_cursor


def main():
    with pg_cursor() as (conn, cur):
        result = cur.execute("Select 'hi'").fetchall()
        print(result)


if __name__ == "__main__":
    main()
