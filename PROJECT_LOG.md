## 2026-07-03

Goal:
Initialize the project

Completed:
- Repository setup
- The initial research design
- Research sub-questions for phase 1 and 2

Next:
- Re-read article on street names
- Import OSM data

## 2026-07-06 & 2026-07-07

Goals: 
- Re-read article on street names
- Import OSM data

Decisions made:
- Docker for postgis
- osm2pgsql installed on wsl
- python will be used globally installed in wsl also

Completed:
- Design of project architecture
- Re-read the article
- Download Turkey Geofabrik extract (607 MB)
- Enable hstore extension
- Import using osm2pgsql (in 4m25s)

Next:
- Explore schema
- Identify Istanbul boundary
- Extract named streets

## 2026-07-09

Goal:
Ask and answer exploration questions

### Questions for exploration of the dataset

#### Dataset overview

- What is the size and structure of the imported OSM dataset?
- Which tables were created by osm2pgsql? 
- What is the size of each table? 

#### Data model
- Which imported table best represents street features for this research?
- What information is available for street features? 
- What attributes are available in each of the main tables? 
- Can all required information be obtained from a single table? If not, where is the missing information stored? 

#### Feature representation

- What uniquely identifies a feature? 
- Can a single street be represented by multiple OSM line features?
- Can several features have the same name? 
- What kind of details are there?

#### Preparing the research dataset  

- How to approach filtering the roads/streets of istanbul to create a smaller dataset?
- Which street types should be included in the analysis? 
- Are street names standardized? 

Completed:
- Questions answered
- Queries saved in .sql files
- Explore schema
- Identify Istanbul boundary
- Create and initial view of roads in Istanbul
- Data visually checked in QGIS

Next:
- Extract named streets

## 2026-07-20

Goal:
- Build a clean research dataset containing Istanbul street features with usable names
- Initial exploration and validation of “dere” street-name matches

### Questions

- Which records should be included in the named-street dataset?
    historic gives the old water infrastructure elements
    water and waterway gives water related elements
    tunnel includes culverts where waterway is stream
    if i only create named streets i might miss some of these extra features
- Should unnamed roads be excluded? no since i found some extra features but in the percantages or any calculations this should be kept in consideration
- Should every OSM segment remain separate at this stage? yes for now, the next table should be combined
- Which fields should the dataset keep? in addition to osm_id, name, highway, and geometry, there should be historic, water, waterway, and tunnel. 
- Are osm_id, name, highway, and geometry enough for now? no start conservatively then delete later if needed 

- Which street names contain the character sequence “dere,” regardless of capitalization?
- What distinct street names contain “dere”?
- Which matches clearly refer to water, and which are false positives or ambiguous?
    Classification could be something like this: 
    1. Clear water-related term
    2. Possibly water-related; requires validation
    3. False positive / unrelated use
    4. Unclear
- How consistent are the names in spelling, capitalization, spacing, and abbreviations?
    - Does capitalization vary?
    - Are suffixes written consistently?
    - Are abbreviations used, such as Sk., Sok., Cd., or full words?
    - Are words joined or separated?
    - Are Turkish characters preserved consistently?
    - Does the same street appear under slightly different spellings?
- How should a unique street be defined when one street contains multiple OSM line segments?
- Should analysis count line segments, unique names, or spatially distinct streets?

Expected outputs: 

- A reproducible istanbul_named_streets view or table.
- A candidate list of names containing dere.
- A preliminary classification of clear, ambiguous, and false-positive matches.
- A documented decision about what must be resolved before calculating percentages.

Notes:
A street name may occur across multiple OSM segments, and identical names may refer to different streets in different locations. The final counting method therefore requires a spatially informed definition of a unique street.


## 2026-07-22

Update to decisions:
- for the table of roads from lines none of the fields will be added to osm_id, name, highway, and geometry from lines table. since the tunnel, historic, water, and waterway does not add much for roads. they are going to be useful for further research, thus can be added in coming stages to keep things simple in this step.

## 2026-07-23

Goal:
- Create tables & explore:
    1. Istanbul road segments - table: istanbul_road_segments
    2. Named Istanbul road segments - table: istanbul_named_road_segments
    3. Dere candidate segments - discover if: 
            the same dere street is split into many segments,
            identical names occur in separate locations,
            spelling variants exist,
            some substring matches are false positives.
    4. Define and create combined streets - table: istanbul_streets
    5. Recalculate dere candidates at street level - table: dere_candidates


Data quality observation: The name attribute contained NULL values for unnamed road segments. No blank or whitespace-only names were found, so no additional cleaning of the name field was required at this stage. From Istanbul_road_segments to Istanbul_named_road_segments the feature count went from 239458 to 89885. Which means roughly 37.5% of the Istanbul road segments have a usable name, while about 62.5% are unnamed or blank.

## 2026-12-07

Goal:
- Complete baseline checks:
    1. Structure
    2. Counts
    3. Checks passed
    4. Spatial properties: LineString geometries, SRID 3857.
- Snapshot: 
    1. its table name, 
    2. primary key on id, and GiST index on way. Explain why later classification edits won’t automatically update it.

Completed:
- Baseline checks done and sql file created:
    1. Structure:  one row per road segment; classifications joined by exact street-name string; zero dere candidate segments without a classification
        "unique_street_name"	"segment_count"	"classification"
        14	112	"not_water"
        29	78	"uncertain"
        232	917	"water"
        29797	91930	NULL
    2. Counts: 93,037 segments, 30,072 distinct names       
    3. Checks passed:
        - unchanged join row count
            after the join of classified dere including names with the named road segments both istanbul_named_road_segments and istanbul_roads_classified has 93037 rows
        - unique, non-NULL IDs;
            "total_rows"	"distinct_ids"	"non_null_ids"
            93037	93037	93037
        - zero NULL, empty or invalid geometries
        - geometry_type and CRS pairs
            "count"	"geometry_type"	"crs_id"
            93037	"ST_LineString"	3857
        - zero empty or space-only names
       
- Limitations: only dere names reviewed; name labels do not establish historical waterways; identical names share a classification even on separate streets.

- Created istanbul_roads_classified_snapshot with primary key id and a GiST spatial index on way. Its 93,037 rows and classification totals match the view. It stores the query results at creation time, so later classification edits require an explicit refresh or rebuild.