-- 05_export_dere_candidates.sql
-- Purpose: Create a list to review for street names that contains "dere".
-- This script creates a list of grouped road segments in Istanbul where the name attribute contains "dere".

SELECT
    street_name,
    COUNT(*) AS segment_count,
    'unreviewed' AS classification,
    '' AS review_note
FROM public.istanbul_named_road_segments
WHERE street_name ILIKE '%dere%'
GROUP BY street_name
ORDER BY street_name;