rm shark-attacks-ncl.sqlite
sqlite3 shark-attacks-ncl.sqlite

DROP TABLE IF EXISTS CONSERVATION_STATUS;
CREATE TABLE CONSERVATION_STATUS (
    id VARCHAR(2) PRIMARY KEY,
    id_long VARCHAR(25),
    cat VARCHAR(20),
    desc VARCHAR(100)
);

.mode csv
.import --skip 1 conservation_status.csv CONSERVATION_STATUS
.mode markdown
select * from CONSERVATION_STATUS;

DROP TABLE IF EXISTS LUNAR_PHASIS;
CREATE TABLE LUNAR_PHASIS(
    id VARCHAR2(15) PRIMARY KEY,
    phase VARCHAR2(15),
    www_phase VARCHAR2(50),
    illuminated_portion_northern VARCHAR2(60),
    illuminated_portion_south  VARCHAR2(60),
    visibility VARCHAR2(60),
    average_moonrise_time  VARCHAR2(5),
    culmination  VARCHAR2(5),
    average_moonset_time  VARCHAR2(5),
    www_illustration_north_png  VARCHAR2(100),
    www_illustration_south_png VARCHAR2(100),
    www_photo_jpg VARCHAR2(100)
);

.mode csv
.import --skip 1 lunar_phases.csv LUNAR_PHASIS
.mode markdown
select id, phase from LUNAR_PHASIS;

DROP TABLE IF EXISTS SHARKS;
CREATE TABLE SHARKS(
    id VARCHAR(20) PRIMARY KEY,
    description VARCHAR(23),
    scientific_name VARCHAR(26),
    conservation_status VARCHAR(2),
    FOREIGN KEY (conservation_status) REFERENCES CONSERVATION_STATUS(id)
);

.mode csv
.import --skip 1 sharks.csv sharks
.mode markdown
select * from sharks;



DROP TABLE IF EXISTS SHARK_ATTACKS_NCL;
create table SHARK_ATTACKS_NCL (
    case_number VARCHAR(12) PRIMARY KEY,
    date TEXT,
    moon_phase_rate INTEGER,
    moon_phase VARCHAR(15),
    year_month VARCHAR(7),
    year INTEGER,
    month VARCHAR(10),
    dow VARCHAR(9),
    season VARCHAR(6),
    type VARCHAR(10),
    country VARCHAR(13),
    country_code_ISO_3166_1 VARCHAR(3),
    commune_nom VARCHAR(11),
    coast VARCHAR(4),
    location VARCHAR(30),
    details_plage VARCHAR(50),
    code_cog INTEGER,
    province VARCHAR(4),
    geo_point VARCHAR(30),
    activity VARCHAR(13),
    name VARCHAR(25),
    sex VARCHAR(1),
    age INTEGER,
    injury VARCHAR(15),
    is_fatal VARCHAR(1),
    time VARCHAR(5),
    day_part VARCHAR(3),
    species VARCHAR(11),
    species_1 VARCHAR(11),
    species_2 VARCHAR(11),
    skark_size_centimeters INTEGER,
    source VARCHAR(100),
    www_sharkattack_file VARCHAR(100),
    www_nc1 VARCHAR(100),
    sharkattack_id VARCHAR(12),
    FOREIGN KEY (moon_phase) REFERENCES LUNAR_PHASIS(id),
    FOREIGN KEY (species_1) REFERENCES SHARKS(ID),
    FOREIGN KEY (species_2) REFERENCES SHARKS(ID)
);

.mode csv
.import --skip 1 shark-attacks-ncl.csv SHARK_ATTACKS_NCL

ALTER TABLE SHARK_ATTACKS_NCL ADD COLUMN month_number INTEGER
    GENERATED ALWAYS AS (CAST(strftime('%m', date) AS INTEGER)) VIRTUAL;

update SHARK_ATTACKS_NCL set age=null where length(age) = 0;
update SHARK_ATTACKS_NCL set code_cog=null where length(code_cog) = 0;
update SHARK_ATTACKS_NCL set skark_size_centimeters=null where length(skark_size_centimeters) = 0;


clear
docker run \
--mount type=bind,source="$(pwd)",target=/home/schcrwlr \
--rm -it \
schemacrawler/schemacrawler \
/opt/schemacrawler/bin/schemacrawler.sh \
--server=sqlite \
--database=shark-attacks-ncl.sqlite \
--info-level=standard \
--command=schema \
--output-file=shark-attacks-ncl.png

file shark-attacks-ncl.png
xdg-open shark-attacks-ncl.png


sqlite3 shark-attacks-ncl.sqlite
.mode markdown

--Nb attaques par année
select 
    year as "Year",
    count(*) as nb_attacks
from shark_attacks_ncl
group by year
order by year desc limit 10;

-- Pourcentage d'attaques par type de requin globalement
select species,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by species
order by nb_attacks desc;

-- Répartition des attaques par
-- spot et par commune, par province
select commune_nom,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by commune_nom
order by nb_attacks desc;

select province,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by province
order by nb_attacks desc;

-- Attaques par saison
select season,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by season
order by nb_attacks desc;

-- Attaques par mois
select month,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by month
order by nb_attacks desc;

select month_number,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by month_number
order by month_number asc;

-- Nb attaques mortelles vs. non mortelles
select is_fatal,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by is_fatal
order by nb_attacks desc;


-- age ds victimes
select age,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by age
order by age desc;

-- attaques par tranches d'ages
select cast(age/10 as integer) as age_cat,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by age_cat
order by age_cat asc;


select cast(skark_size_centimeters/100 as integer) as shark_size_cat,
    count(*) as nb_attacks
from SHARK_ATTACKS_NCL
group by shark_size_cat
order by shark_size_cat asc;