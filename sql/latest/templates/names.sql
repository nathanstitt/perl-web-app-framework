--------------------------------------------------
-- The main table for the templates,
-- holds the name of the template, and is a tree
-- like the groups & perms tables.
--------------------------------------------------
create sequence templates_names_seq;
create table templates_names (
 id integer default nextval('templates_names_seq') primary key,
 tid text not null,
 name varchar(30)
);
create index templates_index1 on templates_names(name);
create unique index templates_index2 on templates_names(tid);



-- a function that when passed a id from a template
-- will return a string like /usr/local/bin
CREATE function template_path(text) returns text as 
'DECLARE
    template_tid ALIAS FOR $1;
    temp RECORD;
    return_val text;
 BEGIN
   return_val:='''';
   FOR temp IN 
	select name from templates_names
	where name != '''' and  tid <<< template_tid 
		or tid=template_tid order by tid desc LOOP
      if return_val = '''' THEN
        return_val:=temp.name;
      else
        return_val:=temp.name||''/''||return_val;
      END if;
   END LOOP;
   return ''/''||return_val;
 END;' 
language 'plpgsql';


--------------------------------------------------
-- A function to determine the the next available
-- tid for the templates_names table.  Mainly used when 
-- inserting a new template object.
--------------------------------------------------
CREATE FUNCTION templates_next_tid(int) RETURNS text AS
   'DECLARE
	id_val ALIAS for $1;
	thread text;
	largest_thread text;
	tid_length int;
	tid_like text;
	sub_tid int;
   BEGIN
	IF id_val = '''' THEN
		select max(tid) from templates_names into largest_thread where char_length(tid) = 2;
		thread := '''';
	ELSE 
		select tid from templates_names into thread where id = id_val;
		IF NOT FOUND THEN
			RAISE EXCEPTION ''templates_names.id % not found'', id_val;
		END IF;
		tid_length := char_length(thread);
		IF tid_length=0 THEN
			sub_tid:=1;
		ELSE
			sub_tid:=tid_length+1;
		END IF;
		tid_like := thread;
		select 
			substr(tid,sub_tid,2) as r_tid
		from
			templates_names
		into 
			largest_thread
		where
			char_length(tid) > tid_length
		and
			tid like (tid_like || ''%'')
		order by 
			r_tid desc 
		limit 1;
		IF NOT FOUND THEN
			largest_thread := '''';
		END IF;
	END IF;
	RETURN thread || _next_tid(largest_thread);
   END;'
language 'plpgsql';
