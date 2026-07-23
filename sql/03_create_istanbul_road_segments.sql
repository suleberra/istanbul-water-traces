-- 03_create_istanbul_road_segments.sql
-- Purpose: Create a table of road segments that are in the boundaries of Istanbul.
-- This script creates a table of all the road segments in Istanbul by using the administrative boundary polygon from osm.


CREATE TABLE istanbul_road_segments AS
SELECT
    lines.osm_id AS id,
    lines.name AS street_name,
    lines.highway,
    lines.way
FROM planet_osm_polygon AS boundaries
JOIN planet_osm_line AS lines
    ON ST_Intersects(boundaries.way, lines.way)
WHERE boundaries.name = 'İstanbul'
  AND lines.highway IS NOT NULL;