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


-- =============================================================
-- 04.12.2026
-- =============================================================

-- -------------------------------------------------------------
-- Aufgabe 2: Sortiment und Verkaeufe pro Distribution Center
-- Grain products = Produkt, Grain order_items = Position.
-- Fan-out-Gefahr: Direkter JOIN wuerde jedes Produkt so oft
-- zaehlen, wie es verkauft wurde.
-- Loesung: order_items auf Grain "Produkt" verdichten -> JOIN 1:1.
--
-- Ergebnis: 10 Center, zusammen 29.120 Produkte und
--           180.905 Positionen (Stand 03.12.)
-- -------------------------------------------------------------
SELECT
  dc.id AS center_id,
  dc.name AS logistik_center,
  COUNT(p.id) AS anzahl_produkte,
  SUM(oi.anzahl_positionen) AS anzahl_positionen
FROM `bigquery-public-data.thelook_ecommerce.products` AS p
LEFT JOIN `bigquery-public-data.thelook_ecommerce.distribution_centers` AS dc
  ON p.distribution_center_id = dc.id
LEFT JOIN (
  SELECT
    product_id,
    COUNT(*) AS anzahl_positionen
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  GROUP BY product_id
) AS oi
  ON p.id = oi.product_id
GROUP BY dc.id, dc.name
ORDER BY dc.id;

-- Gegenprobe Produkte (pro Center identisch)
SELECT
  distribution_center_id,
  COUNT(*) AS anzahl_produkte
FROM `bigquery-public-data.thelook_ecommerce.products`
GROUP BY distribution_center_id
ORDER BY distribution_center_id;

-- Gegenprobe Positionen: 180.905 = Summe der Center -> passt
-- Hinweis: thelook wird neu erzeugt (gestern 181.850).
--          Gegenprobe immer im selben Durchlauf machen.
SELECT
  COUNT(*) AS anzahl_positionen
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- -------------------------------------------------------------
-- Aufgabe 3: Fan-out erkennen, ohne auszufuehren (FALSCH)
-- Grain des Ergebnisses: 1 Zeile = 1 Position
--   (+ 1 Zeile pro nie verkauftem Produkt wegen LEFT JOIN)
-- COUNT(p.id)        -> FALSCH: Grain Produkt != Ergebnis-Grain
-- SUM(oi.sale_price) -> RICHTIG: Grain Position = Ergebnis-Grain
--
-- Nachweis (ohne dc): COUNT(p.id) = 180.960 statt 29.120
--   = 180.905 Positionen + 55 nie verkaufte Produkte
-- Merksatz: Nach dem JOIN gibt es keine "eigenen" Tabellen mehr,
--           nur eine Ergebnistabelle mit einem Grain.
-- -------------------------------------------------------------
SELECT
  COUNT(p.id) AS anzahl_produkte,   -- aufgeblaeht!
  SUM(oi.sale_price) AS umsatz      -- korrekt
FROM `bigquery-public-data.thelook_ecommerce.products` AS p
LEFT JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
  ON p.id = oi.product_id;


-- -------------------------------------------------------------
-- Aufgabe 4b: Kunden nach Geschlecht, Kette ohne Subquery
-- Grain des Ergebnisses: Position (+ User ohne Bestellung).
--   Anzahl User         (Grain User)       -> COUNT(DISTINCT u.id)
--   Anzahl Bestellungen (Grain Bestellung) -> COUNT(DISTINCT o.order_id)
--   Umsatz              (Grain Position)   -> SUM, passt zum Ergebnis
--
-- Entscheidungsregel Fan-out:
--   1. Grain des JOIN-Ergebnisses bestimmen
--   2. Zaehlungen groeberer Ebenen   -> COUNT(DISTINCT id)
--   3. Summen groeberer Ebenen       -> vorverdichten
--      (SUM(DISTINCT) ist FALSCH: entfernt gleiche Werte, nicht Zeilen)
--   4. Summen auf dem Ergebnis-Grain -> einfach summieren
--   5. Immer Gegenprobe
--
-- Ergebnis: F 50.278 / 62.987 / 5.085.843,95
--           M 49.722 / 62.133 / 5.713.057,22
-- Gegenproben: 100.000 User, 125.120 Bestellungen,
--              10.798.901,17 Umsatz -> alles passt
-- (Aufgabe 4 mit zwei Subqueries lieferte dieselben Zahlen; die
--  Subquery auf orders war ueberfluessig, da order_id dort
--  schon eindeutig ist.)
-- -------------------------------------------------------------
SELECT
  u.gender,
  COUNT(DISTINCT u.id) AS anzahl_user,
  COUNT(DISTINCT o.order_id) AS anzahl_bestellungen,
  ROUND(SUM(oi.sale_price), 2) AS umsatz
FROM `bigquery-public-data.thelook_ecommerce.users` AS u
LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
  ON u.id = o.user_id
LEFT JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
  ON o.order_id = oi.order_id
GROUP BY u.gender;

-- Gegenprobe Bestellungen: 125.120 = 62.987 + 62.133 -> passt
SELECT
  COUNT(*) AS anzahl_bestellungen
FROM `bigquery-public-data.thelook_ecommerce.orders`;
