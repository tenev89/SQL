-- JOINs on two schemas:
--   movie(id, title, yr, director, budget, gross), actor(id, name), casting(movieid, actorid, ord)
--   teacher(id, dept, name, phone, mobile), dept(id, name)
-- Source: SQLZoo, "More JOIN operations" and "Using Null" tutorials
--   (https://sqlzoo.net/wiki/More_JOIN_operations, https://sqlzoo.net/wiki/Using_Null)

-- 1. List all Star Trek movies with their id, title and year, ordered by year.
SELECT id, title, yr
FROM movie
WHERE title LIKE '%Star Trek%'
ORDER BY yr;

-- 2. Get the cast list for the film 'Alien'.
--    The movie is looked up by title instead of a hard-coded id, so the query still works if ids change.
SELECT actor.name
FROM actor
  JOIN casting ON actor.id = casting.actorid
  JOIN movie ON movie.id = casting.movieid
WHERE movie.title = 'Alien';

-- 3. List the films in which 'Harrison Ford' has appeared.
SELECT movie.title
FROM movie
  JOIN casting ON movie.id = casting.movieid
  JOIN actor ON actor.id = casting.actorid
WHERE actor.name = 'Harrison Ford';

-- 4. List the films from 1962 together with their leading star (ord = 1).
SELECT movie.title, actor.name
FROM movie
  JOIN casting ON movie.id = casting.movieid
  JOIN actor ON actor.id = casting.actorid
WHERE movie.yr = 1962
  AND casting.ord = 1;

-- 5. List the teachers who have NULL for their department.
SELECT name
FROM teacher
WHERE dept IS NULL;

-- 6. List all teachers with their department name, including teachers without a department.
SELECT teacher.name AS teacher, dept.name AS department
FROM teacher
  LEFT JOIN dept ON teacher.dept = dept.id;

-- 7. Show each department and its number of staff, including departments with no staff (Engineering).
SELECT dept.name AS department, COUNT(teacher.name) AS staff
FROM teacher
  RIGHT JOIN dept ON teacher.dept = dept.id
GROUP BY dept.name;
