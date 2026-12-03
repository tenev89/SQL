-- Aggregate functions on the "world" table: world(name, continent, area, population, gdp)
-- Source: SQLZoo, "SUM and COUNT" tutorial (https://sqlzoo.net/wiki/SUM_and_COUNT)

-- 1. For each continent, show the number of countries with a population of at least 10 million.
SELECT continent, COUNT(name) AS countries
FROM world
WHERE population >= 10000000
GROUP BY continent;

-- 2. What is the total population of Estonia, Latvia and Lithuania?
SELECT SUM(population) AS total_population
FROM world
WHERE name IN ('Estonia', 'Latvia', 'Lithuania');

-- 3. Give the total GDP of Africa.
SELECT SUM(gdp) AS total_gdp
FROM world
WHERE continent = 'Africa';
