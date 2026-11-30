DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db;
USE library_db;

CREATE TABLE AUTHOR (
    author_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50),
    PRIMARY KEY (author_id)
);

CREATE TABLE PUBLISHER (
    publisher_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50),
    PRIMARY KEY (publisher_id)
);

CREATE TABLE CATEGORY (
    category_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    PRIMARY KEY (category_id)
);

CREATE TABLE BOOK (
    book_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    price DECIMAL(10,2),
    publish_year INT,
    author_id INT NOT NULL,
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (book_id),
    FOREIGN KEY (author_id) REFERENCES AUTHOR(author_id) ON DELETE CASCADE,
    FOREIGN KEY (publisher_id) REFERENCES PUBLISHER(publisher_id),
    FOREIGN KEY (category_id) REFERENCES CATEGORY(category_id)
);

CREATE TABLE MEMBER (
    member_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    join_date DATE NOT NULL,
    PRIMARY KEY (member_id)
);

CREATE TABLE LOAN (
    loan_id INT NOT NULL,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE NULL,
    PRIMARY KEY (loan_id),
    FOREIGN KEY (book_id) REFERENCES BOOK(book_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
);

CREATE TABLE REVIEW (
    review_id INT NOT NULL,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    rating INT NOT NULL,
    review_date DATE NOT NULL,
    PRIMARY KEY (review_id),
    CHECK (rating BETWEEN 1 AND 5),
    UNIQUE (book_id, member_id),
    FOREIGN KEY (book_id) REFERENCES BOOK(book_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES MEMBER(member_id) ON DELETE CASCADE
);

CREATE VIEW book_details AS
SELECT
    b.book_id,
    b.title,
    b.price,
    b.publish_year,
    b.author_id,
    a.name AS author_name,
    a.country AS author_country,
    b.publisher_id,
    p.name AS publisher_name,
    p.country AS publisher_country,
    b.category_id,
    c.name AS category_name
FROM BOOK b
JOIN AUTHOR a ON b.author_id = a.author_id
JOIN PUBLISHER p ON b.publisher_id = p.publisher_id
JOIN CATEGORY c ON b.category_id = c.category_id;