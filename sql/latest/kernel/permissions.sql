--------------------------------------------------
-- The main table of the permissions.  Like the
-- groups this is set up in a tree.
--------------------------------------------------
create sequence perm_objects_seq;

create table perm_objects(
 pid integer default nextval('perm_objects_seq') primary key,
 tid text not null,
 name varchar(30)
);
create unique index perms_objects_indx on perm_objects(tid);

--------------------------------------------------
--- a function that returns the permissions a
--- user has on an object
--------------------------------------------------
CREATE FUNCTION permissions(int,int) RETURNS text AS
   'DECLARE
	obj ALIAS for $1;
	Puid ALIAS for $2;
   thread text;
	perms int;
BEGIN
   IF obj = NULL THEN
		return 0;
	END IF;
   select tid from perm_objects into thread where pid = obj;
   IF NOT FOUND THEN
      	RAISE EXCEPTION ''perm_objects.tid for % not found'', obj;
   END IF;
   select permissions from user_permissions into perms where (ptid <<< 
	thread or ptid = thread) and uid = Puid order by ptid desc limit 1;
   IF NOT FOUND THEN
		select permissions from group_permissions into perms where 
			( ptid <<< thread or ptid = thread) and gtid in (select tid from groups where tid <<< 
				(select gtid from users where uid=Puid ) 
			or tid = (select gtid from users where uid=Puid))
		order by ptid,gtid limit 1;
	END IF;
	RETURN perms;
END;'
language 'plpgsql';



--------------------------------------------------
-- A function to determine the the next available
-- tid for the perm_objects table.  Mainly used when 
-- inserting a new permission object.
--------------------------------------------------
CREATE FUNCTION perms_next_tid(int) RETURNS text AS
   'DECLARE
	id_val ALIAS for $1;
	thread text;
	largest_thread text;
	tid_length int;
	tid_like text;
	sub_tid int;
   BEGIN
	IF id_val = '''' THEN
		select max(tid) from perm_objects into largest_thread where char_length(tid) = 2;
		thread := '''';
	ELSE 
		select tid from perm_objects into thread where pid = id_val;
		IF NOT FOUND THEN
			RAISE EXCEPTION ''perm_objects.pid % not found'', id_val;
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
			perm_objects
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
