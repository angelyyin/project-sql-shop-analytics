# Генератор учебных данных. Данные ВЫМЫШЛЕННЫЕ, не реальный магазин.
# seed зафиксирован, поэтому результат всегда одинаковый.
import csv
import random
from datetime import date, timedelta

random.seed(42)

CITIES = ["Москва", "Санкт-Петербург", "Казань", "Новосибирск", "Екатеринбург", "Улан-Удэ", "Самара"]
CITY_WEIGHTS = [40, 20, 8, 8, 8, 4, 12]

# категория -> список (название, цена)
CATALOG = {
    "Электроника": [("Наушники", 3500), ("Powerbank", 2200), ("Умная колонка", 6900), ("Клавиатура", 3100), ("Мышь", 1500), ("Веб-камера", 2800)],
    "Дом":         [("Плед", 1900), ("Лампа настольная", 1700), ("Набор посуды", 4200), ("Органайзер", 900), ("Свечи", 600), ("Подушка", 1300)],
    "Спорт":       [("Коврик для йоги", 1600), ("Гантели", 2400), ("Скакалка", 700), ("Бутылка", 800), ("Фитнес-резинки", 1100), ("Рюкзак", 2900)],
    "Книги":       [("Роман", 600), ("Учебник Python", 1500), ("Справочник SQL", 1400), ("Блокнот", 350), ("Комикс", 700), ("Энциклопедия", 2500)],
    "Красота":     [("Крем", 900), ("Шампунь", 650), ("Набор кистей", 1800), ("Маска для лица", 450), ("Парфюм", 4500), ("Гель для душа", 400)],
}

# сезонность по месяцам (ноябрь-декабрь выше)
SEASON = {1: 0.8, 2: 0.8, 3: 1.0, 4: 0.9, 5: 0.9, 6: 0.9, 7: 0.8, 8: 0.9, 9: 1.0, 10: 1.1, 11: 1.6, 12: 1.8}

START, END = date(2025, 1, 1), date(2025, 12, 31)


def rand_date(a, b):
    return a + timedelta(days=random.randint(0, (b - a).days))


# --- клиенты: регистрируются в течение 2025 года, больше в начале
customers = []
for cid in range(1, 2501):
    reg = rand_date(START, END - timedelta(days=5))
    customers.append((cid, random.choices(CITIES, CITY_WEIGHTS)[0], reg))

# --- товары
products = []
pid = 1
for cat, items in CATALOG.items():
    for name, price in items:
        products.append((pid, name, cat, price))
        pid += 1

# популярность товара: у части товаров вес больше (получится ABC, но без перекоса)
# дешёвые товары покупают чаще дорогих
pop = {p[0]: random.uniform(0.4, 2.0) * (3000 / (p[3] + 1500)) for p in products}
# вес категории: электроника и красота популярнее
CAT_W = {"Электроника": 1.3, "Дом": 1.0, "Спорт": 0.8, "Книги": 0.7, "Красота": 1.2}
pop = {p[0]: pop[p[0]] * CAT_W[p[2]] for p in products}

# --- заказы
orders, items = [], []
oid = 1
for cid, city, reg in customers:
    # сколько заказов у клиента: большинство 1-2, есть "постоянные"
    n = random.choices([1, 2, 3, 5, 8], [45, 28, 15, 8, 4])[0]
    last = reg - timedelta(days=1)
    for _ in range(n):
        d = last + timedelta(days=random.randint(1, 14) if _ == 0 else random.randint(10, 90))
        if d > END:
            break
        # сезонность: в низкий сезон часть заказов "сдвигается" или пропадает
        if random.random() > SEASON[d.month] / 1.8 + 0.4:
            last = d
            continue
        status = "cancelled" if random.random() < 0.07 else "completed"
        orders.append((oid, cid, d, status))
        k = random.choices([1, 2, 3, 4], [50, 30, 15, 5])[0]
        chosen = random.choices(products, [pop[p[0]] for p in products], k=k)
        seen = set()
        for p in chosen:
            if p[0] in seen:
                continue
            seen.add(p[0])
            items.append((oid, p[0], random.choices([1, 2, 3], [80, 15, 5])[0], p[3]))
        oid += 1
        last = d

for fname, header, rows in [
    ("data/customers.csv", ["customer_id", "city", "reg_date"], customers),
    ("data/products.csv", ["product_id", "name", "category", "price"], products),
    ("data/orders.csv", ["order_id", "customer_id", "order_date", "status"], orders),
    ("data/order_items.csv", ["order_id", "product_id", "qty", "price"], items),
]:
    with open(fname, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)

print("клиентов:", len(customers), "| товаров:", len(products), "| заказов:", len(orders), "| позиций:", len(items))
