create sequence pub_chapters_seq;
create table pub_chapters (
  id integer default nextval('pub_chapters_seq') primary key,
  book_id integer references pub_books(id)
	on delete cascade 
	on update cascade,
  name varchar(45) null
);
