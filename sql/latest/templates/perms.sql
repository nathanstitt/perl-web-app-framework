
create table templates_text_perms
(
 template_text_id integer references templates_text(id)
	on delete cascade 
	on update cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade 
	on update cascade
);
create unique index templates_perms_index on templates_text_perms(template_text_id,perm_object);


create table templates_names_perms
(
 template_names_id integer references templates_names(id)
	on delete cascade 
	on update cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade 
	on update cascade
);
create unique index templates_names_index on templates_names_perms(template_names_id,perm_object);



