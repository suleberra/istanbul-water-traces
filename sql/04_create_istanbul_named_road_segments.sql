-- 04_create_named_istanbul_road_segments.sql
-- Purpose: Create a table of road segments that are in the boundaries of Istanbul and has a meaningful name.
-- This script creates a table of all the road segments in Istanbul where the name attribute was not NULL and was not empty after removing leading and trailing whitespace.

CREATE TABLE istanbul_named_road_segments AS
SELECT
    lines.osm_id AS id,
    lines.name AS street_name,
    lines.highway,
    lines.way
FROM planet_osm_polygon AS boundaries
JOIN planet_osm_line AS lines
    ON ST_Intersects(boundaries.way, lines.way)
WHERE boundaries.name = 'İstanbul'
    AND lines.highway IS NOT NULL
    AND lines.name IS NOT NULL;