# LibraryQML

A program for managing a library.

<p align="center">
  <img src="1.png">
</p>

1- Create the books table in the MySQL/MariaDB database: 
```bash
CREATE TABLE books (
    isbn CHAR(13) NOT NULL,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    publisher VARCHAR(255) NOT NULL,
    price DECIMAL(65,2) NOT NULL,
    year SMALLINT UNSIGNED NOT NULL,
    edition VARCHAR(50) NOT NULL,
    PRIMARY KEY (isbn),
    CONSTRAINT chk_books_isbn_min_13 CHECK (CHAR_LENGTH(isbn) >= 13),
    CONSTRAINT chk_books_isbn_digits CHECK (isbn REGEXP '^[0-9]{13}$')
);
``` 

2 - Compile LibraryQt
```bash
cmake .
make
```

3 - Run LibraryQt
```
./appLibraryQML
```

4 - Enter the hostname, database, username and password, and click OK. Example:

<p align="left">
  <img src="2.png">
</p>
