create table templates_archives
(
 template_text_id integer not null references templates_text(id)
	on delete cascade 
	on update cascade,
 version decimal null,
 created timestamp default now() not null,
 template text null
);
create unique index templates_archive_index on templates_archives(template_text_id,version);
