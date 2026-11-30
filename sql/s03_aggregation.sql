-- S3: Aggregation · Datensatz: bigquery-public-data.new_york_citibike.citibike_stations

-- Aufgabe 1: Anzahl Stationen, Summe und Durchschnitt der Kapazität pro Region
-- Gegenprobe: 2401 + 78 + 28 + 12 = 2519 Stationen
-- nach Review: ORDER BY ergänzt, Durchschnitt auf 1 Nachkommastelle gerundet
SELECT
  region_id,
  COUNT(*) AS anzahl_stationen,
  SUM(capacity) AS summe_kapazitaet,
  ROUND(AVG(capacity), 1) AS durchschnitt_kapazitaet
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
GROUP BY region_id
ORDER BY summe_kapazitaet DESC;

-- Aufgabe 2: Nur Regionen mit mehr als 50 Stationen (HAVING filtert Gruppen)
-- nach Review: COUNT(*) statt Alias im HAVING (Alias geht nur in BigQuery)
SELECT
  region_id,
  COUNT(*) AS anzahl_stationen,
  SUM(capacity) AS summe_kapazitaet,
  AVG(capacity) AS durschnitt_kapazitaet
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
GROUP BY region_id
HAVING COUNT(*) > 50;

-- Aufgabe 3: Nur installierte Stationen (WHERE), nur Regionen mit Ø-Kapazität > 20 (HAVING)
-- nach Review: im HAVING mit dem echten Wert filtern, gerundet wird nur für die Anzeige
SELECT
  region_id,
  ROUND(AVG(capacity), 1) AS avg_capacity
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
WHERE is_installed
GROUP BY region_id
HAVING AVG(capacity) > 20
ORDER BY avg_capacity;

-- Aufgabe 4: Anzahl Stationen und Gesamtkapazität pro Größenklasse
-- Gegenprobe: 480 + 1383 + 656 = 2519 Stationen; 75.228 Docks (gleich wie pro Region)
-- Erkenntnis: große Stationen = 19 % der Stationen, aber 38 % der Kapazität
SELECT
  CASE
    WHEN capacity < 20 THEN "klein"
    WHEN capacity >=20 AND capacity <=39 THEN "mittel"
    WHEN capacity >=40 THEN "groß"
    ELSE "keine Kategorie"
  END AS groessenklasse,
  COUNT(*) AS anzahl_stationen,
  SUM(capacity) AS gesamtkapazitaet
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
GROUP BY groessenklasse
ORDER BY
  CASE
    WHEN groessenklasse = "klein" THEN 3
    WHEN groessenklasse = "mittel" THEN 2
    WHEN groessenklasse = "groß" THEN 1
    ELSE 4
  END;