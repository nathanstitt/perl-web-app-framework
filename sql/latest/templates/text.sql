create sequence templates_text_seq;

create table templates_text (
 id integer default nextval('templates_text_seq') primary key,
 modified timestamp default now() not null,
 template text
);

-- A function that when passed a template id and a userid,
-- will return the id from the templates_text table to use.
CREATE FUNCTION template_id(int,int) RETURNS int AS
   'DECLARE
	template_id ALIAS for $1;
	user ALIAS for $2;
	return_val int;
   BEGIN
	select 
		u.templates_text_id
 	from 
		templates_users u
	into
		return_val
	where
		u.templates_names_id = template_id
	and
		u.uid = user;
	IF NOT FOUND THEN
		select 
			g.templates_text_id
	 	from 
			templates_groups g
		into
			return_val
		where
			g.templates_names_id = template_id
		and
			(g.gtid <<< gtid(user) or g.gtid = gtid(user))
		order by g.gtid asc limit 1;
	END IF;
	RETURN return_val;
   END;'
language 'plpgsql';
