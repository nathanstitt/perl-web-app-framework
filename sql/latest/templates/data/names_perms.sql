insert into templates_names_perms (
	template_names_id,
	perm_object
) values (
	currval('templates_names_seq'),
	currval('perm_objects_seq')
);