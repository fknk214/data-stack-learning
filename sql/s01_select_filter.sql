-- S1: SELECT & Filter · Datensatz: bigquery-public-data.new_york_citibike.citibike_stations

-- Aufgabe 1: name, capacity, num_bikes_available für 20 Stationen
-- Erkenntnis: LIMIT senkt die gescannten Bytes nicht (95,6 KB mit und ohne LIMIT)
Select name, capacity, num_bikes_available FROM `bigquery-public-data.new_york_citibike.citibike_stations` Limit 20;

-- Aufgabe 2: Kapazität >= 50 und (nicht installiert ODER nicht vermietend)
-- Mit Klammern 23 Zeilen, ohne Klammern 104 Zeilen (AND bindet stärker als OR)
Select 
  name, 
  capacity,
  is_installed,
  is_renting
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
WHERE
  capacity >=50 AND (
  is_installed = FALSE 
  or is_renting = FALSE);

-- Aufgabe 3: Kapazität zwischen 20 und 30 (BETWEEN ist an beiden Grenzen inklusiv)
SELECT
  name,
  capacity
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
WHERE 
  capacity between 20 AND 30 order by capacity desc;

-- Aufgabe 4: Stationen mit "Broadway" im Namen, unabhängig von Groß-/Kleinschreibung
SELECT
  name
FROM `bigquery-public-data.new_york_citibike.citibike_stations`
WHERE lower(name) like "%broadway%";

-- Aufgabe 5: Data Profiling – NULLs pro Spalte zählen (Ergebnis: 2.519 Zeilen, keine NULLs)
SELECT
  count(*) AS alle_zeilen,
  countif(region_id is null) as region_id_null,
  countif(capacity is null) as capacity_null,
  countif(num_bikes_available is null) as num_bikes_available_null,
  countif(is_installed is null) as is_installed_null,
  countif(last_reported is null) as last_reported_null
FROM `bigquery-public-data.new_york_citibike.citibike_stations`;