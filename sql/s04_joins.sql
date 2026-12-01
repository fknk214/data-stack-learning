-- =============================================================
-- S4 JOINs
-- Datensatz: bigquery-public-data.thelook_ecommerce
-- Datum: 01.12.2026
-- =============================================================

-- -------------------------------------------------------------
-- Vorab: Citi Bike passt nicht zum Joinen
-- citibike_trips.start_station_id (INT64, alte Nummern wie 3122)
-- citibike_stations.station_id (STRING, UUIDs = aktueller Snapshot)
-- -> trotz CAST 0 Treffer beim INNER JOIN. Zwei ID-Systeme nach
--    Systemwechsel. Edge Case fuer spaeter (Join ueber Namen).
-- -------------------------------------------------------------


-- -------------------------------------------------------------
-- Aufgabe 0: Datenmodell (FK -> PK, Kardinalitaet)
-- -------------------------------------------------------------
-- order_items.order_id                        -> orders.order_id          n:1
-- order_items.user_id                         -> users.id                 n:1  (denormalisiert)
-- order_items.product_id                      -> products.id              n:1
-- order_items.inventory_item_id               -> inventory_items.id       1:1
-- orders.user_id                              -> users.id                 n:1
-- products.distribution_center_id             -> distribution_centers.id  n:1
-- inventory_items.product_id                  -> products.id              n:1
-- inventory_items.product_distribution_center_id
--                                             -> distribution_centers.id  n:1  (denormalisiert)
-- events.user_id (nullable)                   -> users.id                 n:1


-- -------------------------------------------------------------
-- Aufgabe 1.1: User gesamt
-- Ergebnis: 100.000
-- -------------------------------------------------------------
SELECT
  COUNT(*) AS anzahl_user
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- -------------------------------------------------------------
-- Aufgabe 1.2: User mit mindestens einer Bestellung
-- INNER JOIN = nur User mit Bestellung.
-- DISTINCT noetig, weil 1:n -> User mit 3 Bestellungen = 3 Zeilen.
-- Ergebnis: 79.896
-- -------------------------------------------------------------
SELECT
  COUNT(DISTINCT u.id) AS user_mit_bestellung
FROM `bigquery-public-data.thelook_ecommerce.users` AS u
INNER JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
  ON u.id = o.user_id;


-- -------------------------------------------------------------
-- Aufgabe 1.3: User ohne Bestellung (Anti-Join)
-- LEFT JOIN behaelt alle User, IS NULL rechts = kein Treffer.
-- Ergebnis: 20.104
-- -------------------------------------------------------------
SELECT
  COUNT(*) AS user_ohne_bestellung
FROM `bigquery-public-data.thelook_ecommerce.users` AS u
LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
  ON u.id = o.user_id
WHERE o.order_id IS NULL;


-- -------------------------------------------------------------
-- Aufgabe 1.4: Gegenprobe
-- 79.896 + 20.104 = 100.000 -> passt
-- Hinweis: thelook ist synthetisch und wird neu erzeugt,
-- Zahlen koennen sich an anderen Tagen leicht aendern.
-- -------------------------------------------------------------

-- =============================================================
-- S4 JOINs
-- Datensatz: bigquery-public-data.thelook_ecommerce
-- Datum: 01.12.2026
-- =============================================================

-- -------------------------------------------------------------
-- Vorab: Citi Bike passt nicht zum Joinen
-- citibike_trips.start_station_id (INT64, alte Nummern wie 3122)
-- citibike_stations.station_id (STRING, UUIDs = aktueller Snapshot)
-- -> trotz CAST 0 Treffer beim INNER JOIN. Zwei ID-Systeme nach
--    Systemwechsel. Edge Case fuer spaeter (Join ueber Namen).
-- -------------------------------------------------------------


-- -------------------------------------------------------------
-- Aufgabe 0: Datenmodell (FK -> PK, Kardinalitaet)
-- -------------------------------------------------------------
-- order_items.order_id                        -> orders.order_id          n:1
-- order_items.user_id                         -> users.id                 n:1  (denormalisiert)
-- order_items.product_id                      -> products.id              n:1
-- order_items.inventory_item_id               -> inventory_items.id       1:1
-- orders.user_id                              -> users.id                 n:1
-- products.distribution_center_id             -> distribution_centers.id  n:1
-- inventory_items.product_id                  -> products.id              n:1
-- inventory_items.product_distribution_center_id
--                                             -> distribution_centers.id  n:1  (denormalisiert)
-- events.user_id (nullable)                   -> users.id                 n:1


-- -------------------------------------------------------------
-- Aufgabe 1.1: User gesamt
-- Ergebnis: 100.000
-- -------------------------------------------------------------
SELECT
  COUNT(*) AS anzahl_user
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- -------------------------------------------------------------
-- Aufgabe 1.2: User mit mindestens einer Bestellung
-- INNER JOIN = nur User mit Bestellung.
-- DISTINCT noetig, weil 1:n -> User mit 3 Bestellungen = 3 Zeilen.
-- Ergebnis: 79.896
-- -------------------------------------------------------------
SELECT
  COUNT(DISTINCT u.id) AS user_mit_bestellung
FROM `bigquery-public-data.thelook_ecommerce.users` AS u
INNER JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
  ON u.id = o.user_id;


-- -------------------------------------------------------------
-- Aufgabe 1.3: User ohne Bestellung (Anti-Join)
-- LEFT JOIN behaelt alle User, IS NULL rechts = kein Treffer.
-- Ergebnis: 20.104
-- -------------------------------------------------------------
SELECT
  COUNT(*) AS user_ohne_bestellung
FROM `bigquery-public-data.thelook_ecommerce.users` AS u
LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
  ON u.id = o.user_id
WHERE o.order_id IS NULL;


-- -------------------------------------------------------------
-- Aufgabe 1.4: Gegenprobe
-- 79.896 + 20.104 = 100.000 -> passt
-- Hinweis: thelook ist synthetisch und wird neu erzeugt,
-- Zahlen koennen sich an anderen Tagen leicht aendern.
-- -------------------------------------------------------------


-- -------------------------------------------------------------
-- Aufgabe 2: Umsatz pro Distribution Center
-- Status 'Complete', geliefert in 2025.
-- Fachliche Entscheidung: delivered_at (= geliefert 2025).
-- Alternative: created_at (= bestellt 2025) -> andere Zahlen.
--
-- LEFT JOIN: Positionen ohne Produkt/Center wuerden als NULL-Zeile
--            sichtbar bleiben statt still aus dem Umsatz zu fallen.
-- GROUP BY id + name: Gleichnamige Center werden nicht vermischt.
-- ROUND nur fuer die Anzeige, sortiert wird ungerundet.
--
-- Ergebnis: 10 Center, 9.811 Positionen, 588.666,38 Umsatz
--           (Top: Houston TX mit 81.805,70)
-- -------------------------------------------------------------
SELECT
  dc.id AS center_id,
  dc.name AS logistik_center,
  COUNT(*) AS anzahl_positionen,
  ROUND(SUM(oi.sale_price), 2) AS umsatz
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
  ON oi.product_id = p.id
LEFT JOIN `bigquery-public-data.thelook_ecommerce.distribution_centers` AS dc
  ON p.distribution_center_id = dc.id
WHERE oi.status = 'Complete'
  AND oi.delivered_at >= '2025-01-01'
  AND oi.delivered_at < '2026-01-01'
GROUP BY dc.id, dc.name
ORDER BY SUM(oi.sale_price) DESC;


-- -------------------------------------------------------------
-- Aufgabe 2: Gegenprobe
-- Nur die Ausgangstabelle, gleiche Filter, KEIN Join.
-- Muss der Summe aller Center entsprechen.
-- Bei n:1-Joins geht nichts verloren -> die Probe zeigt v. a.,
-- dass keine Zeilen verdoppelt wurden (Thema S5).
-- Ergebnis: 9.811 Positionen, 588.666,38 Umsatz -> passt
-- -------------------------------------------------------------
SELECT
  COUNT(*) AS anzahl_positionen,
  ROUND(SUM(sale_price), 2) AS umsatz
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE status = 'Complete'
  AND delivered_at >= '2025-01-01'
  AND delivered_at < '2026-01-01';