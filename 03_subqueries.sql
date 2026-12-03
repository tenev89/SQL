-- Subqueries (SELECT within SELECT) on the "world" table: world(name, continent, area, population, gdp)
-- Source: SQLZoo, "SELECT within SELECT" tutorial (https://sqlzoo.net/wiki/SELECT_within_SELECT_Tutorial)

-- 1. Show the countries in Europe with a per capita GDP greater than the United Kingdom's.
SELECT name
FROM world
WHERE continent = 'Europe'
  AND gdp / population > (SELECT gdp / population FROM world WHERE name = 'United Kingdom');

-- 2. Which countries have a GDP greater than every country in Europe?
--    Some countries have a NULL gdp, which would make ALL(...) return no rows, so they are filtered out.
SELECT name
FROM world
WHERE gdp > ALL (SELECT gdp FROM world WHERE continent = 'Europe' AND gdp IS NOT NULL);

-- 3. List each country whose population is larger than Russia's.
SELECT name
FROM world
WHERE population > (SELECT population FROM world WHERE name = 'Russia');
