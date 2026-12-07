-- creates the table to import classification csv into
CREATE TABLE dere_classified (
	street_name text,
	segment_count int,
	classification text NOT NULL CHECK (classification IN ('water', 'not_water', 'uncertain')),
	review_note text,
	PRIMARY KEY (street_name)
);

--imports classification csv into postgresql table
COPY dere_classified(street_name, segment_count, classification, review_note) 
FROM '/data/processed/dere_name_review.csv' DELIMITER ',' CSV HEADER;

-- joins classifications and review notes to named road segments
SELECT
	a.id,
	a.street_name,
	a.highway,
	a.way,
	b.classification,
	b.review_note
FROM istanbul_named_road_segments as a
LEFT JOIN dere_classified AS b ON a.street_name = b.street_name;

--checks for missing classifications among dere candidate segments
SELECT
	a.id,
	a.street_name,
	a.highway,
	a.way,
	b.classification,
	b.review_note
FROM istanbul_named_road_segments as a
LEFT JOIN dere_classified AS b ON a.street_name = b.street_name
WHERE a.street_name ILIKE '%dere%' AND b.classification IS NULL ;

-- creates view of classified named roads
CREATE VIEW istanbul_roads_classified AS
SELECT
	a.id,
	a.street_name,
	a.highway,
	a.way,
	b.classification,
	b.review_note
FROM istanbul_named_road_segments as a
LEFT JOIN dere_classified AS b ON a.street_name = b.street_name;