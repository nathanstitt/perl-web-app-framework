create table pub_formats (
  book_id integer references pub_books(id)
	on delete cascade 
	on update cascade,
  name varchar(45) not null,
  location varchar(45) not null
);