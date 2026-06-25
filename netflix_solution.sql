--DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix(
	show_id	VARCHAR(7),
	type VARCHAR(10),
	title VARCHAR(200),
	director VARCHAR(250),	
	casts VARCHAR(1000),
	country	VARCHAR(200),
	date_added VARCHAR(100),
	release_year INT,	
	rating	VARCHAR(50),
	duration VARCHAR(100),
	listed_in	VARCHAR(100),
	description VARCHAR(300)
 );
 CREATE VIEW  a AS
 SELECT * FROM netflix;
 SELECT 
 COUNT(*) as total_content
 FROM netflix;

 SELECT 
 DISTINCT type
 FROM netflix;

SELECT 
DISTINCT director
FROM netflix;

---1. Find the number of movies vs TV Shows
CREATE VIEW type_count AS
SELECT 
type,
COUNT(*) as total_count
FROM netflix
GROUP BY type ;


---2. Find the most common rating for movies and TV shows
CREATE VIEW top_rating AS
SELECT
type,rating 
FROM
(SELECT 
    type,
    rating,
	COUNT(*),
	RANK() OVER(PARTITION BY type ORDER BY COUNT(*) DESC) as ranking
FROM netflix
GROUP BY 1,2) AS t1
WHERE ranking=1;

---3.List all movies released in a specific year(ex-2020).
CREATE VIEW year_2020 AS
SELECT * FROM netflix
WHERE type = 'Movie'
AND
release_year = 2020;

---4.Find the top 5 countries with the most content on Netflix
CREATE VIEW most_content AS
SELECT UNNEST(STRING_TO_ARRAY (country, ','))AS new_country,
COUNT(show_id)AS total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

---5.Identify the longest movie.
CREATE VIEW max_duration AS
SELECT title,type, duration FROM netflix
WHERE type='Movie'
AND
duration=(SELECT MAX(duration) FROM netflix);

---6.Find the content that added in the last 5 years.
CREATE VIEW last_five_year AS
SELECT *
FROM netflix
WHERE TO_DATE(date_added, 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '5 years';

---7.Find all the movies/TV shows by director 'Rajiv Chilaka'
CREATE VIEW rajiv_chilika AS
SELECT type, title,director FROM netflix
WHERE director ILIKE '%Rajiv Chilaka%';

---8.List all series wwith more than 5 seasons
CREATE VIEW more_than_5_seasons AS
SELECT type,duration
FROM netflix
WHERE
type='TV Show'
AND
SPLIT_PART(duration,' ',1)::numeric  >5 ;



---9.Count the no. content items in each genre
CREATE VIEW num_content_in_genre AS
SELECT 
     UNNEST(STRING_TO_ARRAY(listed_in,',')) as genre,
     COUNT(show_id) as total_content
FROM netflix
GROUP BY 1;

---10.Find each year and the average numbers of each content released by India on netflix.
---Return top 5 year with highest average content release.
CREATE OR REPLACE VIEW indian_content AS
SELECT 
    EXTRACT(YEAR FROM TO_DATE(date_added,'Month DD, YYYY')) AS year,
    COUNT(*) AS total_content
FROM netflix
WHERE country ILIKE '%India%'
  AND date_added IS NOT NULL
GROUP BY 1;

SELECT 
    year,
    total_content,
    ROUND(AVG(total_content) OVER (), 2) AS avg_content_per_year
FROM indian_content
ORDER BY total_content DESC
LIMIT 5;

---11. List all the movies which are documentries
CREATE VIEW documentaries AS
SELECT * FROM netflix
WHERE listed_in ILIKE '%Documentaries%'
AND
type='Movie';

---12.Find all the content without a director
CREATE VIEW content_without_director AS
SELECT * FROM netflix
WHERE
director IS NULL;

---13. Find how many movioes actor 'Salman Khan' appeared in last 10 years:
CREATE VIEW SalmanKhan_movies AS
SELECT * FROM netflix
WHERE casts ILIKE '%Salman Khan%'
AND 
release_year > EXTRACT(YEAR FROM CURRENT_DATE)-10;

---14. Find  the top 10 actors who have appeared in the highest number of movies produced in india.
CREATE VIEW top_indian_actors AS
SELECT 
UNNEST(STRING_TO_ARRAY(casts,',')) as indian_actors,
COUNT(*) as total_content
FROM netflix
WHERE country ILIKE 'India'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;

---15.Categorise the content based on the presence of the keyword 'Kill','violence' in the description field,
---Label content containing these keywords as 'Bad' and all other content as 'Good'. Count how many items
---fall into each category
CREATE VIEW category AS
WITH new_table AS (
SELECT *,
CASE
WHEN
description ILIKE '%Kill%'
OR
description ILIKE '%violence%' THEN 'Bad_Content'
ELSE 'Good_Content'
END category
FROM netflix
)
SELECT 
category,
COUNT(*) as total_content
FROM new_table
GROUP BY 1;

---16.
CREATE VIEW content_category AS
 (
SELECT 
    CASE
        WHEN rating IN ('TV-MA','R','NC-17') THEN 'Adult Content'
        WHEN rating IN ('TV-14','PG-13','TV-PG','PG') THEN 'Teen/Family Content'
        WHEN rating IN ('TV-G','G','TV-Y','TV-Y7','TV-Y7-FV') THEN 'Kids Content'
        ELSE 'Unrated / Other Content'
    END AS content_category,
    COUNT(*) AS total_titles
FROM netflix
WHERE rating IS NOT NULL
GROUP BY 1
ORDER BY total_titles DESC
)
SELECT * FROM netflix