create sequence templates_users_seq;

create table templates_users (
 templates_names_id integer references templates_names(id)
	on delete cascade 
	on update cascade,
 templates_text_id integer references templates_text(id)
	on delete cascade 
	on update cascade,
 uid integer references users(uid)
	on delete cascade 
	on update cascade
);

create unique index templates_users_index1 on templates_users(templates_names_id,uid);
