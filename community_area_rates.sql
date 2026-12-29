-- Crime rates by community area
-- Builds two small reference tables, then calculates reported crimes
-- per 1,000 residents per year for each of Chicago's 77 community areas.

use chicago_crime;

-- 1. Lookup table: official community area numbers and names
create table if not exists community_areas (
    area_number int primary key,
    area_name varchar(50)
);

truncate table community_areas;

insert into community_areas values
(1,'ROGERS PARK'),
(2,'WEST RIDGE'),
(3,'UPTOWN'),
(4,'LINCOLN SQUARE'),
(5,'NORTH CENTER'),
(6,'LAKE VIEW'),
(7,'LINCOLN PARK'),
(8,'NEAR NORTH SIDE'),
(9,'EDISON PARK'),
(10,'NORWOOD PARK'),
(11,'JEFFERSON PARK'),
(12,'FOREST GLEN'),
(13,'NORTH PARK'),
(14,'ALBANY PARK'),
(15,'PORTAGE PARK'),
(16,'IRVING PARK'),
(17,'DUNNING'),
(18,'MONTCLARE'),
(19,'BELMONT CRAGIN'),
(20,'HERMOSA'),
(21,'AVONDALE'),
(22,'LOGAN SQUARE'),
(23,'HUMBOLDT PARK'),
(24,'WEST TOWN'),
(25,'AUSTIN'),
(26,'WEST GARFIELD PARK'),
(27,'EAST GARFIELD PARK'),
(28,'NEAR WEST SIDE'),
(29,'NORTH LAWNDALE'),
(30,'SOUTH LAWNDALE'),
(31,'LOWER WEST SIDE'),
(32,'LOOP'),
(33,'NEAR SOUTH SIDE'),
(34,'ARMOUR SQUARE'),
(35,'DOUGLAS'),
(36,'OAKLAND'),
(37,'FULLER PARK'),
(38,'GRAND BOULEVARD'),
(39,'KENWOOD'),
(40,'WASHINGTON PARK'),
(41,'HYDE PARK'),
(42,'WOODLAWN'),
(43,'SOUTH SHORE'),
(44,'CHATHAM'),
(45,'AVALON PARK'),
(46,'SOUTH CHICAGO'),
(47,'BURNSIDE'),
(48,'CALUMET HEIGHTS'),
(49,'ROSELAND'),
(50,'PULLMAN'),
(51,'SOUTH DEERING'),
(52,'EAST SIDE'),
(53,'WEST PULLMAN'),
(54,'RIVERDALE'),
(55,'HEGEWISCH'),
(56,'GARFIELD RIDGE'),
(57,'ARCHER HEIGHTS'),
(58,'BRIGHTON PARK'),
(59,'MCKINLEY PARK'),
(60,'BRIDGEPORT'),
(61,'NEW CITY'),
(62,'WEST ELSDON'),
(63,'GAGE PARK'),
(64,'CLEARING'),
(65,'WEST LAWN'),
(66,'CHICAGO LAWN'),
(67,'WEST ENGLEWOOD'),
(68,'ENGLEWOOD'),
(69,'GREATER GRAND CROSSING'),
(70,'ASHBURN'),
(71,'AUBURN GRESHAM'),
(72,'BEVERLY'),
(73,'WASHINGTON HEIGHTS'),
(74,'MOUNT GREENWOOD'),
(75,'MORGAN PARK'),
(76,'OHARE'),
(77,'EDGEWATER');

-- 2. Population by community area
-- Source: City of Chicago Data Portal, "ACS 5 Year Data by Community Area" (t68z-cikk)
create table if not exists area_population (
    area_name varchar(50),
    population int
);

truncate table area_population;

insert into area_population (area_name, population) values
('ALBANY PARK',47830),
('ARCHER HEIGHTS',13875),
('ARMOUR SQUARE',13149),
('ASHBURN',42842),
('AUBURN GRESHAM',46483),
('AUSTIN',100278),
('AVALON PARK',9492),
('AVONDALE',36350),
('BELMONT CRAGIN',73988),
('BEVERLY',19811),
('BRIDGEPORT',33012),
('BRIGHTON PARK',42360),
('BURNSIDE',2229),
('CALUMET HEIGHTS',12078),
('CHATHAM',31440),
('CHICAGO LAWN',52245),
('CLEARING',24710),
('DOUGLAS',18629),
('DUNNING',42548),
('EAST GARFIELD PARK',19855),
('EAST SIDE',23629),
('EDGEWATER',47484),
('EDISON PARK',11398),
('ENGLEWOOD',21337),
('FOREST GLEN',19763),
('FULLER PARK',2186),
('GAGE PARK',34650),
('GARFIELD RIDGE',36265),
('GRAND BOULEVARD',24808),
('GREATER GRAND CROSSING',29052),
('HEGEWISCH',8895),
('HERMOSA',23200),
('HUMBOLDT PARK',55015),
('HYDE PARK',24092),
('IRVING PARK',53535),
('JEFFERSON PARK',26991),
('KENWOOD',14368),
('LAKE VIEW',90652),
('LINCOLN PARK',62067),
('LINCOLN SQUARE',42180),
('LOGAN SQUARE',71354),
('LOOP',38284),
('LOWER WEST SIDE',34177),
('MCKINLEY PARK',15400),
('MONTCLARE',13755),
('MORGAN PARK',21288),
('MOUNT GREENWOOD',19107),
('NEAR NORTH SIDE',91635),
('NEAR SOUTH SIDE',26307),
('NEAR WEST SIDE',65370),
('NEW CITY',40843),
('NORTH CENTER',35782),
('NORTH LAWNDALE',30355),
('NORTH PARK',19259),
('NORWOOD PARK',40074),
('OAKLAND',4373),
('OHARE',16281),
('PORTAGE PARK',64201),
('PULLMAN',6851),
('RIVERDALE',7740),
('ROGERS PARK',53169),
('ROSELAND',37660),
('SOUTH CHICAGO',29072),
('SOUTH DEERING',15100),
('SOUTH LAWNDALE',69554),
('SOUTH SHORE',46276),
('UPTOWN',52674),
('WASHINGTON HEIGHTS',26310),
('WASHINGTON PARK',12362),
('WEST ELSDON',18201),
('WEST ENGLEWOOD',25971),
('WEST GARFIELD PARK',16345),
('WEST LAWN',32451),
('WEST PULLMAN',25159),
('WEST RIDGE',79220),
('WEST TOWN',86453),
('WOODLAWN',24437);

-- Check: should return 77 and 2647621
select count(*), sum(population) from area_population;

-- 3. Crimes per 1,000 residents per year
-- Uses 2024 and 2025 only (two full years), so the count is divided by 2.
-- The year filter sits in the LEFT JOIN's ON clause so areas with no
-- crimes would still appear (a WHERE clause would drop them).
select
    ca.area_number,
    ca.area_name,
    p.population,
    count(c.id) as crimes_2024_2025,
    round(count(c.id) / 2 / p.population * 1000, 1) as crimes_per_1000_per_year
from community_areas ca
join area_population p
    on p.area_name = ca.area_name
left join crimes c
    on c.community_area = ca.area_number
    and c.year in (2024, 2025)
group by ca.area_number, ca.area_name, p.population
order by crimes_per_1000_per_year desc;
