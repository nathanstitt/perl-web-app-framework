create table templates_includes (
 templates_text_id integer references templates_text(id)
	on delete cascade 
	on update cascade,
 templates_names_id integer references templates_names(id)
	on delete cascade 
	on update cascade
);
create index templates_includes_index1 on templates_includes(templates_text_id);
create index templates_includes_index2 on templates_includes(templates_names_id);
