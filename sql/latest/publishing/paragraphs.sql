create sequence pub_paragraphs_seq;
create table pub_paragraphs (
  id integer default nextval('pub_paragraphs_seq') primary key,
  book_id integer references pub_books(id)
	on delete cascade 
	on update cascade,
  chapter_id integer references pub_chapters(id)
	on delete cascade 
	on update cascade,
  section_id integer references pub_sections(id)
	on delete cascade 
	on update cascade,
 para text
);