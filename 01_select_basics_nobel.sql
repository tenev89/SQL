-- SELECT basics on the "nobel" table: nobel(yr, subject, winner)
-- Source: SQLZoo, "SELECT from Nobel" tutorial (https://sqlzoo.net/wiki/SELECT_from_Nobel_Tutorial)

-- 1. Show who won the 1962 prize for literature.
SELECT winner
FROM nobel
WHERE yr = 1962
  AND subject = 'Literature';

-- 2. Give the names of the 'Peace' winners since the year 2000, including 2000.
SELECT winner
FROM nobel
WHERE subject = 'Peace'
  AND yr >= 2000;

-- 3. Show all details (yr, subject, winner) of the literature prize winners for 1980 to 1989 inclusive.
SELECT yr, subject, winner
FROM nobel
WHERE subject = 'Literature'
  AND yr BETWEEN 1980 AND 1989;

-- 4. Show the year, subject and name of the 1980 winners, excluding chemistry and medicine.
SELECT yr, subject, winner
FROM nobel
WHERE yr = 1980
  AND subject NOT IN ('Chemistry', 'Medicine');
