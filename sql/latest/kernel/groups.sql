--------------------------------------------------
-- the user groups, which holds the group tree.
-- although the design is to have this be multi-site
-- there is only on group table, with each
-- sit having it's on leaf from the tree.  This
-- way there can be certain 'master admins' who
-- can have power over all sites.
--------------------------------------------------
CREATE SEQUENCE groups_seq;
create table groups 
( 
 gid integer default nextval('groups_seq') primary key,
 tid text not null,
 name varchar(20) not null
);
create unique index groups_indx on groups(tid);

--------------------------------------------------
--- Each group should have a row in this table,
--- which is their link to the perm_objects table
--- with this link, you can set different users or
--- groups to admin the group.
--------------------------------------------------
create table groups_perms
(
 gid integer references groups(gid)
	on delete cascade 
	on update cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade 
	on update cascade
);
create unique index groups_perms_index on groups_perms(gid,perm_object);


--------------------------------------------------
-- the groups permission objects
-- This table controls which groups have permission
-- on a given permission object.
--------------------------------------------------
create sequence group_permissions_seq;
create table group_permissions
(
 gpid integer default nextval('group_permissions_seq') primary key,
 ptid text not null references perm_objects(tid)
	on delete cascade 
	on update cascade,
 gtid text not null references groups(tid)
	on delete cascade 
	on update cascade,
 permissions smallint not null
);
create unique index groups_perms_indx on group_permissions(gtid,ptid);



--------------------------------------------------
-- A function to determine to return the groups tid
-- that a user belongs to.
--------------------------------------------------
CREATE FUNCTION gtid(int) RETURNS text AS
   'DECLARE
	user ALIAS for $1;
	return_val text;
   BEGIN
	select 
		gtid
	from 
		users
	into
		return_val
 	where 
		uid=user;
	RETURN return_val;
   END;'
language 'plpgsql';

--------------------------------------------------
-- A function to determine to return the groups id
-- that a user belongs to.
--------------------------------------------------
CREATE FUNCTION gid(int) RETURNS int AS
   'DECLARE
	user ALIAS for $1;
	return_val int;
   BEGIN
	select 
		gid
	from 
		groups
	into
		return_val
 	where 
		 tid = gtid(user);
	RETURN return_val;
   END;'
language 'plpgsql';


--------------------------------------------------
-- A function to determine the the next available
-- tid for the groups table.  Mainly used when 
-- inserting a new group.
--------------------------------------------------
CREATE FUNCTION groups_next_tid(int) RETURNS text AS
   'DECLARE
	id_val ALIAS for $1;
	thread text;
	largest_thread text;
	tid_length int;
	tid_like text;
	sub_tid int;
   BEGIN
	IF id_val = '''' THEN
		select max(tid) from groups into largest_thread where char_length(tid) = 2;
		thread := '''';
	ELSE 
		select tid from groups into thread where gid = id_val;
		IF NOT FOUND THEN
			RAISE EXCEPTION ''groups.gid % not found'', id_val;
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
			groups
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