insert into templates_text_perms (
	template_text_id,
	perm_object
) values (
	currval('templates_text_seq'),
	currval('perm_objects_seq')
);

insert into templates_groups (
	templates_names_id,
	templates_text_id,
	gtid
) values (
	currval('templates_names_seq'),
	currval('templates_text_seq'),
	''
);

insert into templates_includes (
	templates_names_id,
	templates_text_id
) values (
	currval('templates_names_seq'),
	currval('templates_text_seq')
);


insert into templates_archives (
	template_text_id,
	version
) values (
	currval('templates_text_seq'),
	.1
);

