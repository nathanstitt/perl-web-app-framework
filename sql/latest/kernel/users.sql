--------------------------------------------------
--- The users table. in real use this will
--- probably have many more fields, but this is
--- all the module needs at the present.
--- Feel free to add more as nessesary
--------------------------------------------------
CREATE SEQUENCE users_seq;
CREATE TABLE users
(
 uid integer default nextval('users_seq') primary key,
 gtid text not null references groups(tid)
	on delete cascade 
	on update cascade,
 login varchar(20) NOT NULL UNIQUE,
 password varchar(100) NOT NULL
);
create index users_indx on users(login);


--------------------------------------------------
--- Each user should have a row in this table,
--- which is their link to the perm_objects table
--- with this link, you can set different users or
--- groups to admin the user.
--------------------------------------------------
create table users_perms
(
 uid integer references users(uid)
	on delete cascade
	on update cascade,
 perm_object integer references perm_objects(pid)
	on delete cascade
	on update cascade
);
create unique index users_perms_index on users_perms(uid,perm_object);


--------------------------------------------------
-- This table controls which users have permission
-- on a given permission object.
--------------------------------------------------
create sequence user_permissions_seq;
create table user_permissions
(
 upid integer default nextval('user_permissions_seq') primary key,
 ptid text not null references perm_objects(tid)
	on delete cascade 
	on update cascade,
 uid integer references users(uid)
	on delete cascade 
	on update cascade,
 permissions smallint not null
);
create unique index users_perms_indx on user_permissions(ptid);
