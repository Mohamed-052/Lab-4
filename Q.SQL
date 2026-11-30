USE library_db;

-- F2.1
SELECT title, price, (SELECT AVG(price) FROM BOOK) AS avg_library_price
FROM book_details
WHERE price > (SELECT AVG(price) FROM BOOK)
ORDER BY price DESC;

-- F2.2
SELECT b.book_id, b.title
FROM BOOK b
WHERE NOT EXISTS (
    SELECT 1
    FROM LOAN l
    WHERE l.book_id = b.book_id
);

SELECT m.member_id, m.name, m.email
FROM MEMBER m
WHERE NOT EXISTS (
    SELECT 1
    FROM LOAN l
    WHERE l.member_id = m.member_id
);

-- F2.3
SELECT category_name, title, price
FROM book_details bd1
WHERE price = (
    SELECT MAX(bd2.price)
    FROM book_details bd2
    WHERE bd2.category_id = bd1.category_id
);

SELECT title, category_name, price
FROM book_details bd1
WHERE price > (
    SELECT AVG(bd2.price)
    FROM book_details bd2
    WHERE bd2.category_id = bd1.category_id
);

-- F2.4
SELECT AVG(loan_count) AS avg_loans_per_member
FROM (
    SELECT m.member_id, COUNT(l.loan_id) AS loan_count
    FROM MEMBER m
    LEFT JOIN LOAN l ON m.member_id = l.member_id
    GROUP BY m.member_id
) AS member_loan_counts;

SELECT m.member_id, m.name, COUNT(l.loan_id) AS total_loans
FROM MEMBER m
LEFT JOIN LOAN l ON m.member_id = l.member_id
GROUP BY m.member_id, m.name
HAVING COUNT(l.loan_id) > (
    SELECT AVG(loan_count)
    FROM (
        SELECT COUNT(l2.loan_id) AS loan_count
        FROM MEMBER m2
        LEFT JOIN LOAN l2 ON m2.member_id = l2.member_id
        GROUP BY m2.member_id
    ) AS sub_counts
);

SELECT a.author_id, a.name
FROM AUTHOR a
WHERE EXISTS (
    SELECT 1
    FROM BOOK b
    JOIN LOAN l ON b.book_id = l.book_id
    WHERE b.author_id = a.author_id
);

-- F2.5
SELECT
    b.book_id,
    b.title,
    COUNT(r.review_id) AS review_count,
    COALESCE(AVG(r.rating), 0) AS avg_rating,
    CASE
        WHEN COUNT(r.review_id) = 0 THEN 'No review'
        WHEN AVG(r.rating) >= 4.5 THEN 'Excellent'
        WHEN AVG(r.rating) >= 3.5 THEN 'Good'
        ELSE 'Fair'
    END AS rating_label
FROM BOOK b
LEFT JOIN REVIEW r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title;

SELECT b.book_id, b.title, AVG(r.rating) AS avg_rating
FROM BOOK b
JOIN REVIEW r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (
    SELECT AVG(rating)
    FROM REVIEW
);

-- F2.6
SELECT country
FROM AUTHOR
WHERE country IS NOT NULL
UNION
SELECT country
FROM PUBLISHER
WHERE country IS NOT NULL;

SELECT DISTINCT a.country
FROM AUTHOR a
WHERE a.country IS NOT NULL
  AND EXISTS (
      SELECT 1
      FROM PUBLISHER p
      WHERE p.country = a.country
  );

SELECT DISTINCT a.country
FROM AUTHOR a
WHERE a.country IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM PUBLISHER p
      WHERE p.country = a.country
  );

SELECT name, 'Author' AS type
FROM AUTHOR
UNION ALL
SELECT name, 'Member' AS type
FROM MEMBER
ORDER BY name ASC;