-- BONUS: Write a query to create a simple data dictionary for the library database schema, listing table names, column names, data types, and whether they are primary keys.
-- 1. Create Branches Table
CREATE TABLE Branches (
    branch_id   INTEGER PRIMARY KEY AUTOINCREMENT
                        NOT NULL,
    branch_name TEXT    NOT NULL,
    address     TEXT,
    city        TEXT,
    phone       TEXT
);

-- 2. Create Genres Table
CREATE TABLE Genres (
    genre_id    INTEGER PRIMARY KEY AUTOINCREMENT
                        NOT NULL,
    genre_name  TEXT    NOT NULL,
    description TEXT
);

-- 3. Create Authors Table
CREATE TABLE Authors (
    author_id  INTEGER PRIMARY KEY AUTOINCREMENT
                       NOT NULL,
    first_name TEXT    NOT NULL,
    last_name  TEXT    NOT NULL,
    birth_year INTEGER,
    country    TEXT
);

-- 4. Create Patrons Table
CREATE TABLE Patrons (
    patron_id         INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name        TEXT    NOT NULL,
    last_name         TEXT    NOT NULL,
    email             TEXT,
    address           TEXT,
    city              TEXT,
    registration_date TEXT    NOT NULL,
    branch_id         INTEGER REFERENCES Branches (branch_id) ON DELETE RESTRICT
                              NOT NULL
);

-- 5. Create Books Table
CREATE TABLE Books (
    book_id          INTEGER PRIMARY KEY AUTOINCREMENT
                             NOT NULL,
    title            TEXT    NOT NULL,
    author_id        INTEGER REFERENCES Authors (author_id) ON DELETE RESTRICT
                             NOT NULL,
    genre_id         INTEGER REFERENCES Genres (genre_id) ON DELETE RESTRICT
                             NOT NULL,
    isbn             TEXT,
    publication_year INTEGER,
    copies_owned     INTEGER DEFAULT (1) 
);

-- 6. Create Loans Table
CREATE TABLE Loans (
    loan_id       INTEGER PRIMARY KEY AUTOINCREMENT
                          NOT NULL,
    book_id       INTEGER REFERENCES Books (book_id) ON DELETE NO ACTION
                          NOT NULL,
    patron_id     INTEGER REFERENCES Patrons (patron_id) ON DELETE RESTRICT
                          NOT NULL,
    branch_id     INTEGER REFERENCES Branches (branch_id) ON DELETE RESTRICT
                          NOT NULL,
    checkout_date TEXT    NOT NULL,
    due_date      TEXT    NOT NULL,
    return_date   TEXT -- NULL if not yet returned
);

-- Import data in all the tables

-- Import -> path of files_name.cvs-> select coma seperated -> finished

-- Workshop Tasks
-- Part 1: Basic SQL Operations and JOIN Queries
-- 1. Basic Selection: Retrieve the titles and publication years of all books published after 2000, ordered by publication year (newest first).

Select 
    title,
    publication_year
from Books
where publication_year > '2000'
order by publication_year desc;

-- 2. Filtering: Find all books with more than 5 copies owned in the fiction genre (genre_id = 1).

Select 
    book_id,
    title,
    copies_owned,
    genre_name,
    description
from Books, Genres
where copies_owned > 5 and genre_name="Fiction";

-- 3. Pattern Matching: List all books whose titles contain the word "History".

Select 
    *
from Books
where title like '%History%';

-- 4. JOIN Operations: Display loan information (loan_id, checkout_date, due_date) along with patron details (first_name, last_name, email) for all loans made in January 2023.

Select 
    l.loan_id,
    l.checkout_date,
    l.due_date,
    p.first_name,
    p.last_name,
    p.email
from Loans as l
Inner Join Patrons as p on l.patron_id = p.patron_id
where l.checkout_date >= '2023-01-01'
and l.checkout_date < '2023-02-01';

-- 5. Multi-table JOIN: Show book details (title, author's full name, genre_name) for each loan, along with the checkout_date and due_date.

Select 
    b.book_id,
    b.title,
    Concat(au.first_name," ",au.last_name) as author_name,
    g.genre_name,
    l.checkout_date,
    l.due_date
from Loans as l
Join Books as b on b.book_id = l.book_id
Join Authors as au on au.author_id = b.author_id
Join Genres as g on g.genre_id = b.genre_id;

-- 6. Self JOIN: Find pairs of patrons who live in the same city. Show both patrons' names and their city.

Select 
    Concat(p1.first_name," " ,p1.last_name) as Patrons_1,
    Concat(p2.first_name," " ,p2.last_name) as Patrons_2,
    p2.city
from Patrons as p1
Join Patrons as p2 on p1.city = p2.city
and p1.patron_id < p2.patron_id;

-- 7. Multi-table JOIN with filtering: Find all fiction books (genre_id = 1) that have been borrowed, along with the patron name and the branch where they were borrowed from.

Select
    b.genre_id,
    b.title,
    p.first_name,
    p.last_name,
    bh.branch_name
from Loans as l
    Join Books as b on b.book_id = l.book_id
    Join Branches as bh on bh.branch_id = l.branch_id
    Join Patrons as p on p.patron_id = l.patron_id
where b.genre_id="1";

-- Part 2: Aggregation and GROUP BY Operations
-- 8. COUNT aggregation: Count the number of books in each genre category.

Select 
    g.genre_name,
    count(b.title) as No_books
from Genres g
    Join Books b on b.genre_id = g.genre_id
    Group by g.genre_name;

-- 9. Multiple aggregations: Calculate the average, minimum, and maximum loan duration (days between checkout and return) for each library branch. Include only returned books.

Select 
    bh.branch_name,
    Round(Avg(Julianday(l.return_date) - Julianday(l.checkout_date)),2) as Avg_Loan_days,
    Max(Julianday(l.return_date) - Julianday(l.checkout_date)) as Maximum_Loan_Days,
    Min(Julianday(l.return_date) - Julianday(l.checkout_date)) as Minimum_Loan_Days
From loans l
    Join Branches bh on bh.branch_id = l.branch_id
    where l.return_date is not null
    Group by bh.branch_name;

-- 10. Conditional aggregation: Find patrons with overdue books (due_date < CURRENT_DATE and return_date = ' '), along with the count of overdue books they have.

Select
    p.patron_id,
    Concat(p.first_name, " " ,p.last_name) as Patrons_name,
    Count(l.loan_id) as overdue_book_count
from Loans l
Join Patrons p on p.patron_id = l.patron_id
where l.due_date < Current_date
Group by p.patron_id;

-- 11. Time-based analysis: Analyze monthly borrowing trends. Show the year, month, number of loans, and number of unique patrons for each month.

Select 
    Strftime('%Y', checkout_date) as Loan_Year,
    Strftime('%m', checkout_date) as Loan_Month,
    Count(loan_id) as Total_Loan,
    Count(Distinct patron_id) as Unique_Patrons
From Loans
Group by Loan_Year, Loan_Month
Order by Loan_Year Asc, Loan_Month Asc;

-- Discussion Questions
-- 1. In our library database, we track which branch a book was borrowed from, but books can exist at multiple branches. How would you modify the schema to track the actual inventory at each branch?

-- Ans. Branches table and Books table are commanly connect with Loans table and all the transaction is going from loan table; so, it will be track-down
--      How many books are there in each branches. But there is one more way is to create new table name Branches_Inventory, this table collect count of
--      books in each branchs.

-- 2. Based on the provided data model, what business questions could library administrators answer using SQL queries that we haven't covered in our exercise?
-- Ans. There are many question like,
--      1. which brnches is selling what kind of books.
--      2. Comparing queries between Branches, Books and Genres like Genres by Authors, High demand Books or Authors.
--      3. Peak days for in each branches. 

-- 3. How would you extend this schema to track additional patron interactions, such as reserved books, late fees, or participation in library programs?
-- Ans. We can update Loans table or Create new table name Resevation and add columns like reserved_id,
--      fees,Late_fees along with forgine keys Loan_id, Book_id, branch_id, Patron_id. In this table we can track 
--      how are reseved and out of them how many are have overdues and the fee fro overdues.

-- 4. For tasks 1-3, how could you combine them into a single, more complex query that finds recent history books with multiple copies?

Select
    b.book_id,
    g.genre_id,
    g.genre_name,
    b.title,
    b.publication_year,
    Count(b.book_id) As Total_copy
From Genres g
Left Join Books b on b.genre_id = g.genre_id
where b.publication_year >'2000'
And g.genre_name = 'History'
group by g.genre_name
order by b.publication_year desc;

-- 5. What performance considerations should be kept in mind when running complex joins and aggregations on large library datasets?
-- Ans. It is so importain to maintain correct syntex and order of keywords, indexing keyword 
--      like select, from, join, where, group by, order by all in one order makes easy to 
--      preform complex queries and it easly understand how data was filltering and organizing.