create sequence pub_sections_seq;
create table pub_sections (
  id integer default nextval('pub_sections_seq') primary key,
  book_id integer references pub_books(id)
	on delete cascade 
	on update cascade,
  chapter_id integer references pub_chapters(id)
	on delete cascade 
	on update cascade,
  name varchar(45) null
);