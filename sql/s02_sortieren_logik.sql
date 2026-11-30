-- S2: Sortieren & Logik · Datensatz: bigquery-public-data.new_york_citibike.citibike_stations

-- Aufgabe 1: Alle verschiedenen region_ids (Ergebnis: 0, 70, 71, 311)
-- nach Review: Klammern bei DISTINCT entfernt – DISTINCT ist keine Funktion, gilt für die ganze Zeile
SELECT
  DISTINCT region_id
FROM `bigquery-public-data.new_york_citibike.citibike_stations` order by region_id;

-- Aufgabe 2 + 3: Stationen in Größenklassen einteilen, sortiert groß → mittel → klein, innerhalb alphabetisch
SELECT
  name, 
  capacity,
  CASE 
    WHEN capacity < 20 THEN "klein" 
    WHEN capacity >=20 AND capacity <=39 THEN "mittel"
    WHEN capacity >=40 THEN "groß"
    ELSE "keine Kategorie"
  END AS groessenklasse
FROM `bigquery-public-data.new_york_citibike.citibike_stations` 
ORDER BY 
  CASE 
    WHEN groessenklasse = "klein" THEN 3
    WHEN groessenklasse = "mittel" THEN 2
    WHEN groessenklasse = "groß" THEN 1
    ELSE 4
  END ASC, 
  name;