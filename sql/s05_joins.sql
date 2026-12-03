-- =============================================================
-- S5a Grain & Fan-out I
-- Datensatz: bigquery-public-data.thelook_ecommerce
-- Datum: 03.12.2026
-- =============================================================

-- -------------------------------------------------------------
-- Grain = Was ist eine Zeile?
--   orders       : 1 Zeile = 1 Bestellung   (num_of_item = Artikel pro Bestellung)
--   order_items  : 1 Zeile = 1 Position
--   orders JOIN order_items : 1 Zeile = 1 Position
-- Regel: Nur Werte aggregieren, deren Grain zum Grain des
--        Ergebnisses passt.
-- -------------------------------------------------------------


-- -------------------------------------------------------------
-- Aufgabe 1.1: Referenzwert direkt aus orders
-- Ergebnis: 181.850
-- -------------------------------------------------------------
SELECT
  SUM(num_of_item) AS anzahl_items_orders
FROM `bigquery-public-data.thelook_ecommerce.orders`;


-- -------------------------------------------------------------
-- Aufgabe 1.2: Fan-out (FALSCH, nur zur Demonstration)
-- Jede Bestellung steht im JOIN-Ergebnis so oft, wie sie
-- Positionen hat. num_of_item (Grain Bestellung) wird darum
-- mehrfach summiert:
--   Bestellung mit 1 Artikel: 1 x 1 = 1  (stimmt zufaellig)
--   Bestellung mit 3 Artikeln: 3 x 3 = 9 (statt 3)
-- -> Summe der Quadrate. Fehler faellt kaum auf, wenn die meisten
--    Bestellungen nur 1 Artikel haben -> Gegenprobe!
--
-- COUNT(oi.id) stimmt, weil es Positionen auf dem Grain
-- "Position" zaehlt.
--
-- Ergebnis: SUM = 344.068 (falsch), COUNT = 181.850 (richtig)
-- -------------------------------------------------------------
SELECT
  SUM(o.num_of_item) AS anzahl_items_orders,   -- aufgeblaeht!
  COUNT(oi.id) AS anzahl_order_items
FROM `bigquery-public-data.thelook_ecommerce.orders` AS o
LEFT JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
  ON o.order_id = oi.order_id;


-- -------------------------------------------------------------
-- Aufgabe 1b: Fan-out reparieren -> erst verdichten, dann joinen
-- Die Subquery bringt order_items auf den Grain "Bestellung"
-- (1 Zeile pro order_id). Danach ist der JOIN 1:1, nichts wird
-- vervielfacht, beide Spalten duerfen summiert werden.
-- (In S6 wird aus der Subquery ein CTE.)
--
-- Ergebnis: 181.850 und 181.850 -> passt
-- -------------------------------------------------------------
SELECT
  SUM(o.num_of_item) AS anzahl_items_orders,
  SUM(oi.anzahl_positionen) AS anzahl_order_items
FROM `bigquery-public-data.thelook_ecommerce.orders` AS o
LEFT JOIN (
  SELECT
    order_id,
    COUNT(*) AS anzahl_positionen
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  GROUP BY order_id
) AS oi
  ON o.order_id = oi.order_id;