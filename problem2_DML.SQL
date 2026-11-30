USE library_db;

-- Authors (includes Spain with no publisher; UK & Egypt authors)
INSERT INTO AUTHOR (author_id, name, country) VALUES
(1, 'Agatha Christie', 'UK'),
(2, 'George Orwell', 'UK'),
(3, 'Ahmed Khaled Tawfik', 'Egypt'),
(4, 'Carlos Ruiz Zafon', 'Spain'),
(5, 'Jane Austen', 'UK');

-- Publishers (Spain has no publisher; UK, USA, Egypt present)
INSERT INTO PUBLISHER (publisher_id, name, country) VALUES
(10, 'HarperCollins', 'UK'),
(20, 'Penguin Random House', 'USA'),
(30, 'Dar El Shorouk', 'Egypt');

-- Categories (Mystery has books with different prices: 12.00, 15.50, 18.00, 28.00)
INSERT INTO CATEGORY (category_id, name) VALUES
(100, 'Mystery'),
(200, 'Fiction'),
(300, 'Dystopian');

-- Books (includes high-priced book above library average, unreviewed book, and unborrowed book)
INSERT INTO BOOK (book_id, title, price, publish_year, author_id, publisher_id, category_id) VALUES
(101, 'And Then There Were None', 15.50, 1939, 1, 10, 100),
(102, 'Murder on the Orient Express', 18.00, 1934, 1, 10, 100),
(103, 'The ABC Murders', 12.00, 1936, 1, 10, 100),
(104, '1984', 14.00, 1949, 2, 20, 300),
(105, 'Animal Farm', 10.00, 1945, 2, 20, 300),
(106, 'Utopia', 12.50, 2008, 3, 30, 200),
(107, 'Phantasia', 11.00, 1995, 3, 30, 200),
(108, 'Eldorado', 13.00, 2009, 3, 30, 200),
(109, 'The Shadow of the Wind', 28.00, 2001, 4, 20, 100),
(110, 'Unborrowed Unreviewed Tome', 24.00, 2022, 3, 30, 200);

-- Members (includes member with more loans than average and member with 0 loans)
INSERT INTO MEMBER (member_id, name, email, join_date) VALUES
(11, 'Alice Smith', 'alice@example.com', '2024-01-15'),
(22, 'Bob Jones', 'bob@example.com', '2024-02-10'),
(33, 'Charlie Brown', 'charlie@example.com', '2024-03-01'),
(44, 'David Miller', 'david@example.com', '2024-03-20'),
(55, 'Emma Watson', 'emma@example.com', '2024-04-05');

-- Loans (Book 110 is never borrowed; Member 55 has 0 loans; Member 11 has 5 loans above average)
INSERT INTO LOAN (loan_id, book_id, member_id, loan_date, return_date) VALUES
(1, 101, 11, '2024-05-01', '2024-05-10'),
(2, 101, 22, '2024-05-12', '2024-05-20'),
(3, 101, 33, '2024-06-01', NULL),
(4, 102, 11, '2024-05-05', '2024-05-15'),
(5, 102, 22, '2024-05-18', NULL),
(6, 104, 11, '2024-05-02', '2024-05-12'),
(7, 104, 33, '2024-05-15', '2024-05-25'),
(8, 104, 44, '2024-06-02', NULL),
(9, 105, 11, '2024-05-08', '2024-05-18'),
(10, 106, 11, '2024-05-10', '2024-05-20'),
(11, 107, 33, '2024-05-11', '2024-05-21'),
(12, 108, 44, '2024-05-12', '2024-05-22');

-- Reviews (9 reviews total; Book 101 has 3 reviews with different ratings 5, 4, 3; Book 110 has no review)
INSERT INTO REVIEW (review_id, book_id, member_id, rating, review_date) VALUES
(1, 101, 11, 5, '2024-05-11'),
(2, 101, 22, 4, '2024-05-21'),
(3, 101, 33, 3, '2024-06-05'),
(4, 102, 11, 5, '2024-05-16'),
(5, 102, 22, 4, '2024-05-25'),
(6, 104, 11, 4, '2024-05-13'),
(7, 105, 11, 3, '2024-05-19'),
(8, 106, 22, 2, '2024-05-22'),
(9, 109, 44, 5, '2024-06-10');