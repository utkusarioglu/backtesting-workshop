DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS animals;

CREATE TEMP TABLE countries (
  id SERIAL PRIMARY KEY,
  country TEXT,
  year INT,
  value FLOAT
);


INSERT INTO countries (country, year, value) VALUES 
  ('usa', 2000, 11),
  ('usa', 2001, 11),
  ('usa', 2002, 12),
  ('ger', 2000, 10),
  ('ger', 2001, 11),
  ('fra', 2000, 11),
  ('fra', 2001, 11)
; 

CREATE TEMP TABLE animals (
  id SERIAL PRIMARY KEY,
  year INT,
  animal TEXT
);

INSERT INTO animals (year, animal) VALUES
  (2000, 'cat'),
  (2001, 'dog'),
  (2002, 'pig')
;

SELECT * FROM countries;
SELECT * FROM animals;

SELECT * FROM countries, animals ORDER BY country, animal;

SELECT *
  FROM countries
  LEFT JOIN animals ON animals.year = countries.year
  ORDER BY country
;

SELECT 
  country,
  value,
  array_agg(animals.year ORDER BY animals.year)
FROM 
  countries
LEFT JOIN 
  animals ON animals.year = countries.year
GROUP BY 
  country,
  value
ORDER BY 
  country
;

SELECT 
  country,
  array_agg(animals.year ORDER BY animals.year)
FROM 
  countries
LEFT JOIN 
  animals ON animals.year = countries.year
GROUP BY 
  country
ORDER BY 
  country
;
