create sequence templates_groups_seq;

create table templates_groups (
 templates_names_id integer references templates_names(id)
	on delete cascade 
	on update cascade,
 templates_text_id integer references templates_text(id)
	on delete cascade 
	on update cascade,
 gtid text references groups(tid)
	on delete cascade 
	on update cascade
);

create unique index templates_groups_index1 on templates_groups(templates_names_id,gtid);
