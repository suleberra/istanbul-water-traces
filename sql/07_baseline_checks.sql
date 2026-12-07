-- one row per classification, counts of road segments and unique street names
SELECT COUNT(DISTINCT street_name) AS unique_street_name,
COUNT (*) AS segment_count,
classification
FROM public.istanbul_roads_classified
GROUP BY(classification);

-- completeness check for istanbul_roads_classified view within scope
SELECT COUNT(*)
FROM public.istanbul_roads_classified
WHERE street_name ILIKE '%dere%' AND classification IS NULL;

-- check wether id uniquely identifies a segment
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS distinct_ids,
    COUNT(id) AS non_null_ids
FROM public.istanbul_roads_classified;

-- null geometry check
SELECT
    COUNT(*) AS null_geometry_count
FROM public.istanbul_roads_classified
WHERE way IS NULL;
 
-- empty geometry check
SELECT
    COUNT(*) AS empty_geometry
FROM public.istanbul_roads_classified
WHERE ST_IsEmpty(way);

-- invalid geometry check
SELECT
    COUNT(*) AS invalid_geometry
FROM public.istanbul_roads_classified
WHERE ST_IsValid(way) IS FALSE;

-- check geometry type and CRS
SELECT COUNT(*),
	ST_GeometryType(way) AS geometry_type,
	ST_SRID(way) AS CRS_id
FROM public.istanbul_roads_classified
GROUP BY(geometry_type, CRS_id);

-- check if streets_name has blanks
SELECT COUNT(*)
FROM public.istanbul_roads_classified
WHERE TRIM(street_name) = '';

--check snapshot classification summary
SELECT COUNT(DISTINCT street_name) AS unique_street_name,
COUNT (*) AS segment_count,
classification
FROM public.istanbul_roads_classified_snapshot
GROUP BY(classification);

-- Compare source and view row counts
SELECT COUNT(*)
FROM public.istanbul_roads_classified;

SELECT COUNT(*)
FROM public.istanbul_named_road_segments;