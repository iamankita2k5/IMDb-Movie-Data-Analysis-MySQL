USE imdb;

/* Now that you have imported the data sets, let’s explore some of the tables. 
 To begin with, it is beneficial to know the shape of the tables and whether any column has null values.
 Further in this segment, you will take a look at 'movies' and 'genre' tables.*/



-- Segment 1:




-- Q1. Find the total number of rows in each table of the schema?
-- Type your code below:
SELECT 'director_mapping' AS table_name, COUNT(*) AS total_rows FROM director_mapping
UNION ALL SELECT 'genre', COUNT(*) FROM genre
UNION ALL SELECT 'movie', COUNT(*) FROM movie
UNION ALL SELECT 'names', COUNT(*) FROM names
UNION ALL SELECT 'ratings', COUNT(*) FROM ratings
UNION ALL SELECT 'role_mapping', COUNT(*) FROM role_mapping ;








-- Q2. Which columns in the movie table have null values?
-- Type your code below:
SELECT
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END)                    AS id_nulls,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END)                 AS title_nulls,
    SUM(CASE WHEN year IS NULL THEN 1 ELSE 0 END)                  AS year_nulls,
    SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END)        AS date_published_nulls,
    SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END)              AS duration_nulls,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END)               AS country_nulls,
    SUM(CASE WHEN worlwide_gross_income IS NULL THEN 1 ELSE 0 END) AS worlwide_gross_income_nulls,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END)             AS languages_nulls,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END)    AS production_company_nulls
FROM movie;








-- Now as you can see four columns of the movie table has null values. Let's look at the at the movies released each year. 
-- Q3. Find the total number of movies released each year? How does the trend look month wise? (Output expected)

/* Output format for the first part:

+---------------+-------------------+
| Year			|	number_of_movies|
+-------------------+----------------
|	2017		|	2134			|
|	2018		|		.			|
|	2019		|		.			|
+---------------+-------------------+



Output format for the second part of the question:
+---------------+-------------------+
|	month_num	|	number_of_movies|
+---------------+----------------
|	1			|	 134			|
|	2			|	 231			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

select year ,count(id) as no_of_movies
from movie
group by year
order by year;

select MONTH(date_published) as month_number , count(id) as no_of_movies
from movie
where date_published IS NOT NULL
group by MONTH(date_published)
order by month_number;








/*The highest number of movies is produced in the month of March.
So, now that you have understood the month-wise trend of movies, let’s take a look at the other details in the movies table. 
We know USA and India produces huge number of movies each year. Lets find the number of movies produced by USA or India for the last year.*/
  
-- Q4. How many movies were produced in the USA or India in the year 2019??
-- Type your code below:

SELECT COUNT(*) AS movie_count
FROM movie
WHERE year = 2019
  AND (country LIKE '%USA%' OR country LIKE '%India%');





/* USA and India produced more than a thousand movies(you know the exact number!) in the year 2019.
Exploring table Genre would be fun!! 
Let’s find out the different genres in the dataset.*/

-- Q5. Find the unique list of the genres present in the data set?
-- Type your code below:
 
 select distinct genre
 from genre
 order by genre;










/* So, RSVP Movies plans to make a movie of one of these genres.
Now, wouldn’t you want to know which genre had the highest number of movies produced in the last year?
Combining both the movie and genres table can give more interesting insights. */

-- Q6.Which genre had the highest number of movies produced overall?
-- Type your code below:

SELECT genre , count(distinct movie_id) as movie_count
FROM genre
GROUP BY genre
ORDER BY movie_count DESC
LIMIT 1;








/* So, based on the insight that you just drew, RSVP Movies should focus on the ‘Drama’ genre. 
But wait, it is too early to decide. A movie can belong to two or more genres. 
So, let’s find out the count of movies that belong to only one genre.*/

-- Q7. How many movies belong to only one genre?
-- Type your code below:

with single_genre as (
	select movie_id
    from genre
    group by movie_id
    having count(genre) =1
) 

select count(*) as single_genre_movie_count 
from single_genre ;             -- 3289
    








/* There are more than three thousand movies which has only one genre associated with them.
So, this figure appears significant. 
Now, let's find out the possible duration of RSVP Movies’ next project.*/

-- Q8.What is the average duration of movies in each genre? 
-- (Note: The same movie can belong to multiple genres.)


/* Output format:

+---------------+-------------------+
| genre			|	avg_duration	|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

select g.genre , round(avg(m.duration),0) as avg_duration
from genre g
join movie m
on g.movie_id = m.id
group by g.genre
order by avg_duration ;







/* Now you know, movies of genre 'Drama' (produced highest in number in 2019) has the average duration of 106.77 mins.
Lets find where the movies of genre 'thriller' on the basis of number of movies.*/

-- Q9.What is the rank of the ‘thriller’ genre of movies among all the genres in terms of number of movies produced? 
-- (Hint: Use the Rank function)


/* Output format:
+---------------+-------------------+---------------------+
| genre			|		movie_count	|		genre_rank    |	
+---------------+-------------------+---------------------+
|drama			|	2312			|			2		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
with rank_summary as(
select genre , count(movie_id) as movie_count ,
       RANK() OVER (ORDER BY COUNT(movie_id) DESC) AS genre_rank
from genre
group by genre
) 
select *
from rank_summary
where genre = 'Thriller';









/*Thriller movies is in top 3 among all genres in terms of number of movies
 In the previous segment, you analysed the movies and genres tables. 
 In this segment, you will analyse the ratings table as well.
To start with lets get the min and max values of different columns in the table*/




-- Segment 2:




-- Q10.  Find the minimum and maximum values in  each column of the ratings table except the movie_id column?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
| min_avg_rating|	max_avg_rating	|	min_total_votes   |	max_total_votes 	 |min_median_rating|min_median_rating|
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
|		0		|			5		|	       177		  |	   2000	    		 |		0	       |	8			 |
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+*/
-- Type your code below:

select 
		MIN(avg_rating)  AS min_avg_rating,
        MAX(avg_rating)  AS max_avg_rating,
        MIN(total_votes)  AS min_total_votes,
        MAX(total_votes)  AS max_total_votes,
        MIN(median_rating)  AS min_median_rating
from ratings;



/* So, the minimum and maximum values in each column of the ratings table are in the expected range. 
This implies there are no outliers in the table. 
Now, let’s find out the top 10 movies based on average rating.*/

-- Q11. Which are the top 10 movies based on average rating?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		movie_rank    |
+---------------+-------------------+---------------------+
| Fan			|		9.6			|			5	  	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
-- It's ok if RANK() or DENSE_RANK() is used too

select title , avg_rating , movie_rank
from(
	select m.title , r.avg_rating, 
		   RANK() over(order by r.avg_rating DESC) as movie_rank
	from movie m
    join ratings r 
    on m.id = r.movie_id
    ) as ranked_movie
where movie_rank <=10;
    






/* Do you find you favourite movie FAN in the top 10 movies with an average rating of 9.6? If not, please check your code again!!
So, now that you know the top 10 movies, do you think character actors and filler actors can be from these movies?
Summarising the ratings table based on the movie counts by median rating can give an excellent insight.*/

-- Q12. Summarise the ratings table based on the movie counts by median ratings.
/* Output format:

+---------------+-------------------+
| median_rating	|	movie_count		|
+-------------------+----------------
|	1			|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
-- Order by is good to have

select r.median_rating , count(m.id) as movie_count
from ratings r
join movie m
on r.movie_id = m.id
group by r.median_rating
order by median_rating ;


SELECT median_rating, COUNT(movie_id) AS movie_count
FROM ratings
GROUP BY median_rating
ORDER BY median_rating;






/* Movies with a median rating of 7 is highest in number. 
Now, let's find out the production house with which RSVP Movies can partner for its next project.*/

-- Q13. Which production house has produced the most number of hit movies (average rating > 8)??
/* Output format:
+------------------+-------------------+---------------------+
|production_company|movie_count	       |	prod_company_rank|
+------------------+-------------------+---------------------+
| The Archers	   |		1		   |			1	  	 |
+------------------+-------------------+---------------------+*/
-- Type your code below:

WITH company_counts AS (
  SELECT m.production_company, COUNT(DISTINCT m.id) AS movie_count
  FROM movie m
  JOIN ratings r 
  ON r.movie_id = m.id
  WHERE r.avg_rating > 8
    AND m.production_company IS NOT NULL
  GROUP BY m.production_company
)
SELECT production_company, movie_count,
       RANK() OVER (ORDER BY movie_count DESC) AS prod_company_rank
FROM company_counts
WHERE movie_count = (SELECT MAX(movie_count) FROM company_counts)
ORDER BY production_company;







-- It's ok if RANK() or DENSE_RANK() is used too
-- Answer can be Dream Warrior Pictures or National Theatre Live or both

-- Q14. How many movies released in each genre during March 2017 in the USA had more than 1,000 votes?
/* Output format:

+---------------+-------------------+
| genre			|	movie_count		|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT g.genre, COUNT(DISTINCT m.id) AS movie_count
FROM movie m
JOIN genre g ON g.movie_id = m.id
JOIN ratings r ON r.movie_id = m.id
WHERE m.date_published >= '2017-03-01'
  AND m.date_published < '2017-04-01'
  AND m.country LIKE '%USA%'
  AND r.total_votes > 1000
GROUP BY g.genre
ORDER BY movie_count DESC, g.genre;








-- Lets try to analyse with a unique problem statement.
-- Q15. Find movies of each genre that start with the word ‘The’ and which have an average rating > 8?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		genre	      |
+---------------+-------------------+---------------------+
| Theeran		|		8.3			|		Thriller	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
SELECT m.title, r.avg_rating, g.genre
FROM movie m
JOIN ratings r ON r.movie_id = m.id
JOIN genre g ON g.movie_id = m.id
WHERE m.title LIKE 'The%'
  AND r.avg_rating > 8
ORDER BY r.avg_rating DESC, m.title, g.genre;








-- You should also try your hand at median rating and check whether the ‘median rating’ column gives any significant insights.
-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?
-- Type your code below:

SELECT COUNT(*) AS movie_count
FROM movie m
JOIN ratings r ON r.movie_id = m.id
WHERE m.date_published >= '2018-04-01'
  AND m.date_published <= '2019-04-01'
  AND r.median_rating = 8;








-- Once again, try to solve the problem given below.
-- Q17. Do German movies get more votes than Italian movies? 
-- Hint: Here you have to find the total number of votes for both German and Italian movies.
-- Type your code below:

SELECT
  SUM(CASE WHEN m.languages LIKE '%German%' THEN r.total_votes ELSE 0 END) AS german_votes,
  SUM(CASE WHEN m.languages LIKE '%Italian%' THEN r.total_votes ELSE 0 END) AS italian_votes,
  CASE
    WHEN SUM(CASE WHEN m.languages LIKE '%German%' THEN r.total_votes ELSE 0 END) >
         SUM(CASE WHEN m.languages LIKE '%Italian%' THEN r.total_votes ELSE 0 END)
    THEN 'Yes' ELSE 'No'
  END AS do_german_movies_get_more_votes
FROM movie m
JOIN ratings r ON r.movie_id = m.id;






-- Answer is Yes

/* Now that you have analysed the movies, genres and ratings tables, let us now analyse another table, the names table. 
Let’s begin by searching for null values in the tables.*/




-- Segment 3:



-- Q18. Which columns in the names table have null values??
/*Hint: You can find null values for individual columns or follow below output format
+---------------+-------------------+---------------------+----------------------+
| name_nulls	|	height_nulls	|date_of_birth_nulls  |known_for_movies_nulls|
+---------------+-------------------+---------------------+----------------------+
|		0		|			123		|	       1234		  |	   12345	    	 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:

SELECT SUM(name IS NULL) AS name_nulls,
       SUM(height IS NULL) AS height_nulls,
       SUM(date_of_birth IS NULL) AS date_of_birth_nulls,
       SUM(known_for_movies IS NULL) AS known_for_movies_nulls
FROM names;






/* There are no Null value in the column 'name'.
The director is the most important person in a movie crew. 
Let’s find out the top three directors in the top three genres who can be hired by RSVP Movies.*/

-- Q19. Who are the top three directors in the top three genres whose movies have an average rating > 8?
-- (Hint: The top three genres would have the most number of movies with an average rating > 8.)
/* Output format:

+---------------+-------------------+
| director_name	|	movie_count		|
+---------------+-------------------|
|James Mangold	|		4			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

WITH top_genres AS (
  SELECT g.genre
  FROM genre g
  JOIN ratings r ON r.movie_id = g.movie_id
  WHERE r.avg_rating > 8
  GROUP BY g.genre
  ORDER BY COUNT(DISTINCT g.movie_id) DESC
  LIMIT 3
),
director_counts AS (
  SELECT n.name AS director_name, COUNT(DISTINCT m.id) AS movie_count
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  JOIN genre g ON g.movie_id = m.id
  JOIN director_mapping dm ON dm.movie_id = m.id
  JOIN names n ON n.id = dm.name_id
  WHERE r.avg_rating > 8
    AND g.genre IN (SELECT genre FROM top_genres)
  GROUP BY n.name
)
SELECT director_name, movie_count
FROM director_counts
ORDER BY movie_count DESC, director_name
LIMIT 3;

-- Q20. Top two actors with movies having median rating >= 8
SELECT n.name AS actor_name, COUNT(DISTINCT m.id) AS movie_count
FROM movies m
JOIN ratings r ON r.movie_id = m.id
JOIN role_mapping rm ON rm.movie_id = m.id
JOIN names n ON n.id = rm.name_id
WHERE r.median_rating >= 8
  AND rm.category = 'actor'
GROUP BY n.id, n.name
ORDER BY movie_count DESC, actor_name
LIMIT 2;

-- Q21. Top three production houses based on total votes for their movies
WITH company_votes AS (
  SELECT m.production_company, SUM(r.total_votes) AS vote_count
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  WHERE m.production_company IS NOT NULL
  GROUP BY m.production_company
)
SELECT production_company, vote_count,
       RANK() OVER (ORDER BY vote_count DESC) AS prod_comp_rank
FROM company_votes
ORDER BY vote_count DESC
LIMIT 3;








/* James Mangold can be hired as the director for RSVP's next project. Do you remeber his movies, 'Logan' and 'The Wolverine'. 
Now, let’s find out the top two actors.*/

-- Q20. Who are the top two actors whose movies have a median rating >= 8?
/* Output format:

+---------------+-------------------+
| actor_name	|	movie_count		|
+-------------------+----------------
|Christain Bale	|		10			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT n.name AS actor_name, COUNT(DISTINCT m.id) AS movie_count
FROM movie m
JOIN ratings r ON r.movie_id = m.id
JOIN role_mapping rm ON rm.movie_id = m.id
JOIN names n ON n.id = rm.name_id
WHERE r.median_rating >= 8
  AND rm.category = 'actor'
GROUP BY n.id, n.name
ORDER BY movie_count DESC, actor_name
LIMIT 2;



/* Have you find your favourite actor 'Mohanlal' in the list. If no, please check your code again. 
RSVP Movies plans to partner with other global production houses. 
Let’s find out the top three production houses in the world.*/

-- Q21. Which are the top three production houses based on the number of votes received by their movies?
/* Output format:
+------------------+--------------------+---------------------+
|production_company|vote_count			|		prod_comp_rank|
+------------------+--------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:
WITH company_votes AS (
  SELECT m.production_company, SUM(r.total_votes) AS vote_count
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  WHERE m.production_company IS NOT NULL
  GROUP BY m.production_company
)
SELECT production_company, vote_count,
       RANK() OVER (ORDER BY vote_count DESC) AS prod_comp_rank
FROM company_votes
ORDER BY vote_count DESC
LIMIT 3;









/*Yes Marvel Studios rules the movie world.
So, these are the top three production houses based on the number of votes received by the movies they have produced.

Since RSVP Movies is based out of Mumbai, India also wants to woo its local audience. 
RSVP Movies also wants to hire a few Indian actors for its upcoming project to give a regional feel. 
Let’s find who these actors could be.*/

-- Q22. Rank actors with movies released in India based on their average ratings. Which actor is at the top of the list?
-- Note: The actor should have acted in at least five Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actor_name	|	total_votes		|	movie_count		  |	actor_avg_rating 	 |actor_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Yogi Babu	|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

WITH actor_stats AS (
  SELECT n.id, n.name AS actor_name,
         SUM(r.total_votes) AS total_votes,
         COUNT(DISTINCT m.id) AS movie_count,
         SUM(r.avg_rating * r.total_votes) / NULLIF(SUM(r.total_votes), 0) AS actor_avg_rating
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  JOIN role_mapping rm ON rm.movie_id = m.id AND rm.category = 'actor'
  JOIN names n ON n.id = rm.name_id
  WHERE m.country LIKE '%India%'
  GROUP BY n.id, n.name
  HAVING COUNT(DISTINCT m.id) >= 5
)
SELECT actor_name, total_votes, movie_count,
       ROUND(actor_avg_rating, 2) AS actor_avg_rating,
       RANK() OVER (ORDER BY actor_avg_rating DESC, total_votes DESC) AS actor_rank
FROM actor_stats
ORDER BY actor_rank
LIMIT 10;








-- Top actor is Vijay Sethupathi

-- Q23.Find out the top five actresses in Hindi movies released in India based on their average ratings? 
-- Note: The actresses should have acted in at least three Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	actress_avg_rating 	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Tabu		|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
WITH actress_stats AS (
  SELECT n.id, n.name AS actress_name,
         SUM(r.total_votes) AS total_votes,
         COUNT(DISTINCT m.id) AS movie_count,
         SUM(r.avg_rating * r.total_votes) / NULLIF(SUM(r.total_votes), 0) AS actress_avg_rating
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  JOIN role_mapping rm ON rm.movie_id = m.id AND rm.category = 'actress'
  JOIN names n ON n.id = rm.name_id
  WHERE m.country LIKE '%India%'
    AND m.languages LIKE '%Hindi%'
  GROUP BY n.id, n.name
  HAVING COUNT(DISTINCT m.id) >= 3
)
SELECT actress_name, total_votes, movie_count,
       ROUND(actress_avg_rating, 2) AS actress_avg_rating,
       RANK() OVER (ORDER BY actress_avg_rating DESC, total_votes DESC) AS actress_rank
FROM actress_stats
ORDER BY actress_rank
LIMIT 5;









/* Taapsee Pannu tops with average rating 7.74. 
Now let us divide all the thriller movies in the following categories and find out their numbers.*/


/* Q24. Select thriller movies as per avg rating and classify them in the following category: 

			Rating > 8: Superhit movies
			Rating between 7 and 8: Hit movies
			Rating between 5 and 7: One-time-watch movies
			Rating < 5: Flop movies
--------------------------------------------------------------------------------------------*/
-- Type your code below:
SELECT m.title, r.avg_rating,
       CASE
         WHEN r.avg_rating > 8 THEN 'Superhit movies'
         WHEN r.avg_rating >= 7 AND r.avg_rating <= 8 THEN 'Hit movies'
         WHEN r.avg_rating >= 5 AND r.avg_rating < 7 THEN 'One-time-watch movies'
         WHEN r.avg_rating < 5 THEN 'Flop movies'
       END AS movie_category
FROM movie m
JOIN ratings r ON r.movie_id = m.id
JOIN genre g ON g.movie_id = m.id
WHERE LOWER(g.genre) = 'thriller'
ORDER BY r.avg_rating DESC, m.title;








/* Until now, you have analysed various tables of the data set. 
Now, you will perform some tasks that will give you a broader understanding of the data in this segment.*/

-- Segment 4:

-- Q25. What is the genre-wise running total and moving average of the average movie duration? 
-- (Note: You need to show the output table in the question.) 
/* Output format:
+---------------+-------------------+---------------------+----------------------+
| genre			|	avg_duration	|running_total_duration|moving_avg_duration  |
+---------------+-------------------+---------------------+----------------------+
|	comdy		|			145		|	       106.2	  |	   128.42	    	 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:
WITH genre_duration AS (
  SELECT g.genre, AVG(m.duration) AS avg_duration
  FROM genre g
  JOIN movie m ON m.id = g.movie_id
  WHERE m.duration IS NOT NULL
  GROUP BY g.genre
)
SELECT genre, ROUND(avg_duration, 2) AS avg_duration,
       ROUND(SUM(avg_duration) OVER (
         ORDER BY genre ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ), 2) AS running_total_duration,
       ROUND(AVG(avg_duration) OVER (
         ORDER BY genre ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_duration
FROM genre_duration
ORDER BY genre;








-- Round is good to have and not a must have; Same thing applies to sorting


-- Let us find top 5 movies of each year with top 3 genres.

-- Q26. Which are the five highest-grossing movies of each year that belong to the top three genres? 
-- (Note: The top 3 genres would have the most number of movies.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| genre			|	year			|	movie_name		  |worldwide_gross_income|movie_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	comedy		|			2017	|	       indian	  |	   $103244842	     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

-- Top 3 Genres based on most number of movies

WITH top_genres AS (
  SELECT genre
  FROM genre
  GROUP BY genre
  ORDER BY COUNT(DISTINCT movie_id) DESC
  LIMIT 3
),
movie_genres AS (
  SELECT DISTINCT g.genre, m.id, m.title, m.year,
         CAST(NULLIF(REPLACE(REPLACE(REPLACE(m.worlwide_gross_income, '$', ''), ' ', ''), ',', ''), '') AS DECIMAL(18,2)) AS gross_income
  FROM movie m
  JOIN genre g ON g.movie_id = m.id
  WHERE g.genre IN (SELECT genre FROM top_genres)
),
ranked_gross AS (
  SELECT genre, year, title AS movie_name, gross_income,
         ROW_NUMBER() OVER (PARTITION BY genre, year ORDER BY gross_income DESC) AS movie_rank
  FROM movie_genres
  WHERE gross_income IS NOT NULL
)
SELECT genre, year, movie_name, gross_income, movie_rank
FROM ranked_gross
WHERE movie_rank <= 5
ORDER BY genre, year, movie_rank;








-- Finally, let’s find out the names of the top two production houses that have produced the highest number of hits among multilingual movies.
-- Q27.  Which are the top two production houses that have produced the highest number of hits (median rating >= 8) among multilingual movies?
/* Output format:
+-------------------+-------------------+---------------------+
|production_company |movie_count		|		prod_comp_rank|
+-------------------+-------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:

WITH company_counts AS (
  SELECT m.production_company, COUNT(DISTINCT m.id) AS movie_count
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  WHERE r.median_rating >= 8
    AND m.production_company IS NOT NULL
    AND POSITION(',' IN m.languages) > 0
  GROUP BY m.production_company
)
SELECT production_company, movie_count,
       RANK() OVER (ORDER BY movie_count DESC) AS prod_comp_rank
FROM company_counts
ORDER BY movie_count DESC
LIMIT 2;






-- Multilingual is the important piece in the above question. It was created using POSITION(',' IN languages)>0 logic
-- If there is a comma, that means the movie is of more than one language


-- Q28. Who are the top 3 actresses based on number of Super Hit movies (average rating >8) in drama genre?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |actress_avg_rating	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Laura Dern	|			1016	|	       1		  |	   9.60			     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
WITH actress_stats AS (
  SELECT n.id, n.name AS actress_name,
         SUM(r.total_votes) AS total_votes,
         COUNT(DISTINCT m.id) AS movie_count,
         SUM(r.avg_rating * r.total_votes) / NULLIF(SUM(r.total_votes), 0) AS actress_avg_rating
  FROM movie m
  JOIN ratings r ON r.movie_id = m.id
  JOIN genre g ON g.movie_id = m.id AND LOWER(g.genre) = 'drama'
  JOIN role_mapping rm ON rm.movie_id = m.id AND rm.category = 'actress'
  JOIN names n ON n.id = rm.name_id
  WHERE r.avg_rating > 8
  GROUP BY n.id, n.name
)
SELECT actress_name, total_votes, movie_count,
       ROUND(actress_avg_rating, 2) AS actress_avg_rating,
       RANK() OVER (ORDER BY movie_count DESC, actress_avg_rating DESC, total_votes DESC) AS actress_rank
FROM actress_stats
ORDER BY actress_rank
LIMIT 3;








/* Q29. Get the following details for top 9 directors (based on number of movies)
Director id
Name
Number of movies
Average inter movie duration in days
Average movie ratings
Total votes
Min rating
Max rating
total movie durations

Format:
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
| director_id	|	director_name	|	number_of_movies  |	avg_inter_movie_days |	avg_rating	| total_votes  | min_rating	| max_rating | total_duration |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
|nm1777967		|	A.L. Vijay		|			5		  |	       177			 |	   5.65	    |	1754	   |	3.7		|	6.9		 |		613		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+

--------------------------------------------------------------------------------------------*/
-- Type you code below:
WITH director_movie_data AS (
  SELECT dm.name_id AS director_id, n.name AS director_name,
         m.id AS movie_id, m.date_published, m.duration,
         r.avg_rating, r.total_votes
  FROM director_mapping dm
  JOIN names n ON n.id = dm.name_id
  JOIN movie m ON m.id = dm.movie_id
  LEFT JOIN ratings r ON r.movie_id = m.id
),
director_gaps AS (
  SELECT director_id, director_name, movie_id, date_published, duration,
         avg_rating, total_votes,
         DATEDIFF(date_published, LAG(date_published) OVER (
           PARTITION BY director_id ORDER BY date_published
         )) AS gap_days
  FROM director_movie_data
),
director_summary AS (
  SELECT director_id, director_name,
         COUNT(DISTINCT movie_id) AS number_of_movies,
         ROUND(AVG(gap_days), 0) AS avg_inter_movie_days,
         ROUND(AVG(avg_rating), 2) AS avg_rating,
         SUM(total_votes) AS total_votes,
         MIN(avg_rating) AS min_rating,
         MAX(avg_rating) AS max_rating,
         SUM(duration) AS total_duration
  FROM director_gaps
  GROUP BY director_id, director_name
)
SELECT director_id, director_name, number_of_movies,
       avg_inter_movie_days, avg_rating, total_votes,
       min_rating, max_rating, total_duration
FROM director_summary
ORDER BY number_of_movies DESC, director_name
LIMIT 9;







