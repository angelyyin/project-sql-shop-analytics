# Запускает все запросы из папки queries/, сохраняет результаты в results/*.csv
# и рисует три графика. Подключение берётся из переменных PGHOST, PGPORT, PGUSER, PGDATABASE.
import glob
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
import psycopg2

conn = psycopg2.connect(
    host=os.environ.get("PGHOST", "localhost"),
    port=os.environ.get("PGPORT", "5432"),
    user=os.environ.get("PGUSER", "postgres"),
    dbname=os.environ.get("PGDATABASE", "shop"),
)

os.makedirs("results", exist_ok=True)
res = {}
for path in sorted(glob.glob("queries/*.sql")):
    name = os.path.basename(path)[:-4]
    with open(path, encoding="utf-8") as f:
        sql = f.read()
    df = pd.read_sql_query(sql, conn)
    df.to_csv(f"results/{name}.csv", index=False)
    res[name] = df
    print(f"{name}: {len(df)} строк")

# --- график 1: выручка по месяцам
m = res["01_revenue_by_month"]
plt.figure(figsize=(8, 4))
plt.bar(pd.to_datetime(m["month"]).dt.strftime("%m"), m["revenue"] / 1000, color="#2f5d8a")
plt.title("Выручка по месяцам, тыс. руб.")
plt.xlabel("Месяц 2025 года")
plt.tight_layout()
plt.savefig("results/revenue_by_month.png", dpi=150)
plt.close()

# --- график 2: ABC-анализ (кривая Парето)
a = res["03_abc_analysis"]
plt.figure(figsize=(8, 4))
plt.plot(range(1, len(a) + 1), a["cum_share_pct"], marker="o", color="#2f5d8a")
plt.axhline(80, color="gray", linestyle="--")
plt.axhline(95, color="gray", linestyle="--")
plt.title("ABC-анализ: накопленная доля выручки, %")
plt.xlabel("Товары по убыванию выручки")
plt.tight_layout()
plt.savefig("results/abc.png", dpi=150)
plt.close()

# --- график 3: дневная выручка и скользящее среднее
d = res["08_moving_average"]
plt.figure(figsize=(8, 4))
plt.plot(pd.to_datetime(d["day"]), d["revenue"], color="#c9d6e3", label="по дням")
plt.plot(pd.to_datetime(d["day"]), d["ma7"], color="#2f5d8a", label="среднее за 7 дней")
plt.title("Дневная выручка")
plt.legend()
plt.tight_layout()
plt.savefig("results/daily_ma7.png", dpi=150)
plt.close()

conn.close()
