-- Creating Table Artists 

CREATE TABLE Artists (
    artist_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    artist_name  TEXT    NOT NULL
                         CHECK (length(trim(artist_name) ) > 0),
    genre        TEXT    NOT NULL
                         CHECK (length(trim(genre) ) > 0),
    country      TEXT    NOT NULL
                         CHECK (length(trim(artist_name) ) > 0),
    active_since DATE    NOT NULL
);

-- Creating Table Songs 

CREATE TABLE Songs (
    song_id          INTEGER PRIMARY KEY AUTOINCREMENT,
    title            TEXT    NOT NULL
                             CHECK (length(trim(title) ) > 0),
    artist_id        INTEGER REFERENCES Artists (artist_id) ON DELETE RESTRICT
                             NOT NULL,
    album            TEXT    CHECK (length(trim(album) ) > 0),
    release_date     DATE,
    duration_seconds INTEGER,
    popularity_score INTEGER
);



-- Creating Table Customers

CREATE TABLE Customers (
    customers_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL
        CHECK (length(trim(first_name) ) > 0),
    last_name TEXT NOT NULL
        CHECK (length(trim(last_name) ) > 0),
    email_id TEXT NOT NULL
        CHECK (email_id like '%_@__%._%'),
    join_date     DATE,
    premium_member boolean
);

-- Creating Table Purchases

CREATE TABLE Purchases (
    purchase_id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id INTEGER REFERENCES Customers (customer_id) ON DELETE RESTRICT,
    song_id INTEGER REFERENCES Songs (song_id) ON DELETE RESTRICT,
    purchase_date DATE,
    price real not null
        check(price > 0.0)
);

-- Creating Table Streams

CREATE TABLE Streams (
    stream_id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id INTEGER REFERENCES Customers (customer_id) ON DELETE RESTRICT,
    song_id INTEGER REFERENCES Songs (song_id) ON DELETE RESTRICT,
    stream_date DATE,
    stream_time time
);


-- Import data in all the tables


Import -> path of files_name.cvs-> select coma seperated -> finished


-- Workshop Tasks

-- 1.Basic Selection: Retrieve the titles and release dates of all songs released in 2022, ordered by release date (newest first).

Select
    title,
    release_date
from Songs
where release_date like "2022%"
order by release_date desc;


-- 2.Filtering: Find all songs with a popularity score greater than 80 and a duration less than 4 minutes (240 seconds).

select
    title,
    popularity_score,
    duration_seconds
from Songs
where popularity_score > "80" and duration_seconds < "240";


-- 3.Pattern Matching: List all artists whose names start with "The".

Select
    artist_name
from Artists
where artist_name like "The%";

-- 4.Multiple Conditions: Find all premium customers who joined in 2022.

Select
    first_name,
    last_name,
    join_date,
    premium_member
from Customers
where premium_member like "true%" and join_date like "2022%";


-- 5.Calculations and Aliasing: Calculate the total duration (in minutes) of all songs in the database and display the result with an appropriate column name.

Select 
    title,
    album,
    round(duration_seconds/60.0,2) as duration_minutes
from Songs;

-- 6.Advanced Filtering: Find the top 5 most expensive song purchases in the database.

Select 
    s.album,
    s.title,
    p.price
from Songs as s, Purchases as p
where s.song_id = p.song_id
order by p.price Desc
Limit 5;

-- 7.Using Multiple Tables Separately: First, find all song_ids from songs with a popularity score above 90. Then, use those song_ids to find purchases of those songs.

Select 
    s.song_id,
    s.popularity_score,
    s.title,
    p.purchase_id,
    p.price
from Songs as s, Purchases as p
where s.popularity_score > 90
group by s.song_id;

-- 8.Range Checking: Find all purchases made between January 1, 2023 and March 31, 2023.

Select 
    p.purchase_date,
    p.price,
    s.title
from Songs as s, Purchases as p
where p.purchase_date between '2023-01-01' And '2023-03-31';

-- 9.Advanced Filtering with ORDER BY: Identify the songs with the highest popularity scores (above 90).

Select 
    song_id,
    popularity_score,
    title
from Songs
where popularity_score > 90
order by popularity_score desc;