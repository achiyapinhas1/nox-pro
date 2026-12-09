CREATE TABLE IF NOT EXISTS products(id INTEGER PRIMARY KEY, name TEXT NOT NULL, price INTEGER NOT NULL CHECK(price>=0), stock INTEGER NOT NULL CHECK(stock>=0), image TEXT NOT NULL DEFAULT '', category TEXT NOT NULL DEFAULT '', active INTEGER NOT NULL DEFAULT 1);
CREATE TABLE IF NOT EXISTS orders(id TEXT PRIMARY KEY, created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, total INTEGER NOT NULL, items TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'demo');
CREATE TRIGGER IF NOT EXISTS reserve_stock BEFORE INSERT ON orders BEGIN
 SELECT CASE WHEN EXISTS(SELECT 1 FROM json_each(NEW.items) j LEFT JOIN products p ON p.id=json_extract(j.value,'$.id') WHERE p.id IS NULL OR p.active<>1 OR p.stock<json_extract(j.value,'$.qty') OR p.price<>json_extract(j.value,'$.price')) THEN RAISE(ABORT,'stock or price changed') END;
 UPDATE products SET stock=stock-(SELECT json_extract(j.value,'$.qty') FROM json_each(NEW.items) j WHERE json_extract(j.value,'$.id')=products.id) WHERE id IN (SELECT json_extract(value,'$.id') FROM json_each(NEW.items));
END;
INSERT OR IGNORE INTO products(id,name,price,stock,image,category) VALUES
(1,'חולצת Essential',8900,30,'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600&fit=crop','חולצות'),
(2,'קפוצ׳ון Urban',17900,20,'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600&fit=crop','קפוצ׳ונים'),
(3,'ג׳ינס Straight',21900,25,'https://images.unsplash.com/photo-1542272604-787c3835535d?w=600&fit=crop','מכנסיים'),
(4,'כובע Classic',7900,40,'https://images.unsplash.com/photo-1588850561407-ed78c282e89b?w=600&fit=crop','כובעים');