
drop sequence templates_names_seq;
create sequence templates_names_seq;
drop table templates;
create table templates_names (
 id integer default nextval('templates_names_seq') primary key,
 tid text not null,
 name varchar(30)
);
create index templates_index1 on templates_names(name);
create unique index templates_index2 on templates_names(tid);

drop sequence templates_text_seq;
create sequence templates_text_seq;
drop table templates_text;
create table templates_text (
 id integer default nextval('templates_text_seq') primary key,
 modified timestamp default now() not null,
 template text
);

drop sequence templates_users_seq;
create sequence templates_users_seq;
drop table templates_users;
create table templates_users (
 templates_names_id integer references templates_names(id)
	on delete cascade,
 templates_text_id integer references templates_text(id)
	on delete cascade,
 uid integer references users(uid)
	on delete cascade
);
create unique index templates_users_index1 on templates_users(templates_names_id,uid);

drop sequence templates_groups_seq;
create sequence templates_groups_seq;
drop table templates_groups;
create table templates_groups (
 templates_names_id integer references templates_names(id)
	on delete cascade,
 templates_text_id integer references templates_text(id)
	on delete cascade,
 gtid text references groups(tid)
	on delete cascade,
);
create unique index templates_groups_index1 on templates_groups(templates_names_id,gtid);

drop table templates_includes;
create table templates_includes (
 templates_text_id integer references templates_text(id)
	on delete cascade,
 templates_names_id integer references templates_names(id)
	on delete cascade
);
create index templates_includes_index1 on templates_includes(templates_text_id);
create index templates_includes_index2 on templates_includes(templates_names_id);

drop table templates_perms;
create table templates_perms
(
 template_text_id integer references templates_text(id)
	on delete cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade
);
create unique index templates_perms_index on templates_perms(template_text_id,perm_object);

drop table templates_archives;
create table templates_archives
(
 template_text_id integer references templates_text(id) not null
	on delete cascade,
 version decimal null,
 created timestamp default now() not null,
 template text not null
);
create unique index templates_archive_index on templates_archives(template_text_id,version);

-- a function that when passed a id from a template
-- will return a string like /test/tester/test2
drop function template_path(text);
CREATE function template_path(text) returns text as 
'DECLARE
    template_tid ALIAS FOR $1;
    temp RECORD;
    return_val text;
 BEGIN
   return_val:='''';
   FOR temp IN select name from templates_names where tid <<< template_tid or tid=template_tid order by tid desc LOOP
      if return_val = '''' THEN
        return_val:=temp.name;
      else
        return_val:=temp.name||''/''||return_val;
      END if;
   END LOOP;
   return ''/''||return_val;
 END;' 
language 'plpgsql';


-- A function that when passed a template id and a userid,
-- will return the id from the templates_text table to use.
drop function template_id(int,int);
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
			g.gtid <<< gtid(user) or g.gtid = gtid(user);
	END IF;
	RETURN return_val;
   END;'
language 'plpgsql';


drop function gtid(int);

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

drop function gid(int);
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


drop function templates_names_next_tid(int);
create function templates_names_next_tid(int) returns text as
'DECLARE
	id_val ALIAS for $1;
	thread text;
	largest_thread text;
	tid_length int;
	tid_like text;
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
		tid_like := thread;
		IF tid_length = 0 THEN
			select 
				substr(tid,0,3) as r_tid
			from
				templates_names
			into 
				largest_thread
			order by 
				r_tid desc 
			limit 1;
		ELSE 
			select 
				substr(tid,tid_length,2) as r_tid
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
	END IF;
	RETURN thread || _next_tid(largest_thread);
   END;'
language 'plpgsql';

drop sequence perm_objects_seq;
create sequence perm_objects_seq;
drop table perm_objects;
create table perm_objects(
 pid integer default nextval('perm_objects_seq') primary key,
 tid text not null,
 name varchar(30)
);
create unique index perms_objects_indx on perm_objects(tid);


CREATE FUNCTION perms_next_tid(int) RETURNS text AS
   'DECLARE
	id_val ALIAS for $1;
	thread text;
	largest_thread text;
	tid_length int;
	tid_like text;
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
		tid_like := thread;
		select 
			substr(tid,tid_length,2) as r_tid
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


drop sequence groups_seq;
CREATE SEQUENCE groups_seq;
drop table groups;
create table groups 
( 
 gid integer default nextval('groups_seq') primary key,
 rid integer not null references realms(rid)
	on delete cascade,
 tid text not null,
 name varchar(20) not null
);
create unique index groups_indx on groups(tid);

drop table groups_perms;
create table groups_perms
(
 gid integer references groups(gid) primary key
	on delete cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade
);
create unique index groups_perms_index on groups_perms(gid,perm_object);

drop table users_perms;
create table users_perms
(
 uid integer references users(uid) primary key
	on delete cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade
);
create unique index users_perms_index on users_perms(uid,perm_object);


DROP FUNCTION groups_next_tid(int);

CREATE FUNCTION groups_next_tid(int) RETURNS text AS
   'DECLARE
	id_val ALIAS for $1;
	thread text;
	largest_thread text;
	tid_length int;
	tid_like text;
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
		tid_like := thread;
		select 
			substr(tid,tid_length,2) as r_tid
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



--------------------------------------------------
--- the groups permission objects
--------------------------------------------------
drop sequence group_permissions_seq;
create sequence group_permissions_seq;
drop table group_permissions;
create table group_permissions
(
 gpid integer default nextval('group_permissions_seq') primary key,
 ptid text not null references perm_objects(tid)
	on delete cascade,
 gtid text not null references groups(tid)
	on delete cascade,
 permissions smallint not null
);
create unique index groups_perms_indx on group_permissions(gtid,ptid);



--------------------------------------------------
--- The users table. in real use this will
--- probably have many more fields, but this is
--- all the module needs at the present.
--- Feel free to add more as nessesary
--------------------------------------------------
drop sequence users_seq;
CREATE SEQUENCE users_seq;
drop table users;
CREATE TABLE users
(
 uid integer default nextval('users_seq') primary key,
 gtid text not null references groups(tid)
	on delete cascade,
 login varchar(20) NOT NULL UNIQUE,
 password varchar(100) NOT NULL
);
create index users_indx on users(login);


--------------------------------------------------
--- the users permission objects
--------------------------------------------------
drop sequence user_permissions_seq;
create sequence user_permissions_seq;
drop table user_permissions;
create table user_permissions
(
 upid integer default nextval('user_permissions_seq') primary key,
 ptid text not null references perm_objects(tid)
	on delete cascade,
 uid integer references users(uid)
	on delete cascade,
 permissions smallint not null
);
create unique index users_perms_indx on user_permissions(ptid);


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
--- create a base for our group tree
--------------------------------------------------
insert into groups (gid,rid,tid,name) values (1,1,'00','Default Group!');

--------------------------------------------------
--- The master user.  All power comes from here :)
--- gotta love that Judeo-Christian ethic ehh?
--  The default password is: change_me
--------------------------------------------------
insert into users (gtid,login,password) values ('00','god','$1$xxpcyyE4$jYfrZnrMdNc4mVfv0SY011');



--------------------------------------------------
--- now make our 'god' a true god by giving him
-- the keys to the kingdom.
--------------------------------------------------
insert into perm_objects (tid,name) values ('','root');

insert into user_permissions (ptid,uid,permissions) values ('',1,15);

