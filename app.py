import os
from flask import Flask, render_template
import mysql.connector
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv('FLASK_SECRET_KEY', 'default_secret_key')


def get_db():
    return mysql.connector.connect(
        host=os.getenv('DB_HOST', 'localhost'),
        user=os.getenv('DB_USER', 'root'),
        password=os.getenv('DB_PASSWORD', ''),
        database=os.getenv('DB_NAME', 'library_db')
    )


@app.route('/')
@app.route('/above-average')
def above_average():
    conn = get_db()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT title, price, (SELECT AVG(price) FROM BOOK) AS avg_library_price
        FROM book_details
        WHERE price > (SELECT AVG(price) FROM BOOK)
        ORDER BY price DESC
    """)
    books = cursor.fetchall()
    cursor.close()
    conn.close()
    return render_template('above_average.html', books=books)


@app.route('/never-borrowed')
def never_borrowed():
    conn = get_db()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT b.book_id, b.title
        FROM BOOK b
        WHERE NOT EXISTS (
            SELECT 1 FROM LOAN l WHERE l.book_id = b.book_id
        )
    """)
    unborrowed_books = cursor.fetchall()

    cursor.execute("""
        SELECT m.member_id, m.name, m.email
        FROM MEMBER m
        WHERE NOT EXISTS (
            SELECT 1 FROM LOAN l WHERE l.member_id = m.member_id
        )
    """)
    inactive_members = cursor.fetchall()

    cursor.close()
    conn.close()
    return render_template(
        'never_borrowed.html',
        unborrowed_books=unborrowed_books,
        inactive_members=inactive_members
    )


@app.route('/best-of-category')
def best_of_category():
    conn = get_db()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT category_name, title, price
        FROM book_details bd1
        WHERE price = (
            SELECT MAX(bd2.price)
            FROM book_details bd2
            WHERE bd2.category_id = bd1.category_id
        )
    """)
    top_category_books = cursor.fetchall()

    cursor.execute("""
        SELECT title, category_name, price
        FROM book_details bd1
        WHERE price > (
            SELECT AVG(bd2.price)
            FROM book_details bd2
            WHERE bd2.category_id = bd1.category_id
        )
    """)
    above_cat_avg_books = cursor.fetchall()

    cursor.close()
    conn.close()
    return render_template(
        'best_of_category.html',
        top_category_books=top_category_books,
        above_cat_avg_books=above_cat_avg_books
    )


@app.route('/active-members')
def active_members():
    conn = get_db()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT AVG(loan_count) AS avg_loans_per_member
        FROM (
            SELECT m.member_id, COUNT(l.loan_id) AS loan_count
            FROM MEMBER m
            LEFT JOIN LOAN l ON m.member_id = l.member_id
            GROUP BY m.member_id
        ) AS member_loan_counts
    """)
    avg_loans_row = cursor.fetchone()

    cursor.execute("""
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
        )
    """)
    above_avg_members = cursor.fetchall()

    cursor.execute("""
        SELECT a.author_id, a.name
        FROM AUTHOR a
        WHERE EXISTS (
            SELECT 1
            FROM BOOK b
            JOIN LOAN l ON b.book_id = l.book_id
            WHERE b.author_id = a.author_id
        )
    """)
    active_authors = cursor.fetchall()

    cursor.close()
    conn.close()
    return render_template(
        'active_members.html',
        avg_loans=avg_loans_row['avg_loans_per_member'] if avg_loans_row else 0,
        above_avg_members=above_avg_members,
        active_authors=active_authors
    )


@app.route('/reviews')
def reviews():
    conn = get_db()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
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
        GROUP BY b.book_id, b.title
    """)
    book_reviews = cursor.fetchall()

    cursor.execute("""
        SELECT b.book_id, b.title, AVG(r.rating) AS avg_rating
        FROM BOOK b
        JOIN REVIEW r ON b.book_id = r.book_id
        GROUP BY b.book_id, b.title
        HAVING AVG(r.rating) > (
            SELECT AVG(rating) FROM REVIEW
        )
    """)
    above_avg_rated_books = cursor.fetchall()

    cursor.close()
    conn.close()
    return render_template(
        'reviews.html',
        book_reviews=book_reviews,
        above_avg_rated_books=above_avg_rated_books
    )


@app.route('/countries-and-people')
def countries_and_people():
    conn = get_db()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT country FROM AUTHOR WHERE country IS NOT NULL
        UNION
        SELECT country FROM PUBLISHER WHERE country IS NOT NULL
    """)
    all_countries = cursor.fetchall()

    cursor.execute("""
        SELECT DISTINCT a.country
        FROM AUTHOR a
        WHERE a.country IS NOT NULL
          AND EXISTS (SELECT 1 FROM PUBLISHER p WHERE p.country = a.country)
    """)
    both_countries = cursor.fetchall()

    cursor.execute("""
        SELECT DISTINCT a.country
        FROM AUTHOR a
        WHERE a.country IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM PUBLISHER p WHERE p.country = a.country)
    """)
    author_only_countries = cursor.fetchall()

    cursor.execute("""
        SELECT name, 'Author' AS type FROM AUTHOR
        UNION ALL
        SELECT name, 'Member' AS type FROM MEMBER
        ORDER BY name ASC
    """)
    people_list = cursor.fetchall()

    cursor.close()
    conn.close()
    return render_template(
        'countries_and_people.html',
        all_countries=all_countries,
        both_countries=both_countries,
        author_only_countries=author_only_countries,
        people_list=people_list
    )


if __name__ == '__main__':
    app.run(debug=True)