create sequence pub_books_seq;
create table pub_books (
  id integer default nextval('pub_books_seq') primary key,
  name varchar(45) not null,
  author_first_name varchar(30) not null,
  author_last_name varchar(30) not null,
  copyright_holder varchar(45) not null,
  copyright_year int not null,
  license text null
);