
drop sequence perm_objects_seq;
create sequence perm_objects_seq;
drop table perm_objects;
create table perm_objects(
 id  integer default nextval('perm_objects_seq') primary key,
 tid text not null,
 name varchar(30)
);
create unique index perms_objects_indx on perm_objects(tid);





drop   sequence perms_seq;
create sequence perms_seq;

drop table perms_allow_objects;
create table perm_allow_objects
(
 id integer default nextval('perms_seq') primary key,
 object integer references perm_objects(id),
 ugid integer not null,
 type char(1) not null
);


drop table perm_deny_objects;
create table perm_deny_objects
(
 id integer default nextval('perms_seq') primary key,
 object integer references perm_objects(id),
 ugid integer not null,
 type char(1) not null
);

drop   sequence perms_type_seq;
create sequence perms_type_seq;
drop table perms_type;
create table perms_type(
 id integer default nextval('perms_type_seq') primary key,
 obid integer,
 perm char(1) not null
);






drop sequence perm_allow_objects_seq;
create sequence perm_allow_objects_seq;
drop table perm_allow_objects;
create table perm_allow_objects
(
 obid integer default nextval('perm_allow_objects_seq') primary key,
 ugid integer not null,
 type char(1) not null
);

drop sequence perm_deny_objects_seq;
create sequence perm_deny_objects_seq;
drop table perm_deny_objects;
create table perm_deny_objects
(
 obid integer default nextval('perm_deny_objects_seq') primary key,
 ugid integer not null,
 perm char(1) not null,
 type char(1) not null
);

drop table perms_type;
create table perms_type(
 obid integer,
 perm char(1) not null
);



select * from perms_type where obid in (
    select id from perm_allow_objects where object = 1 and ( 
	type = 'g' and ugid in (select gid from groups where tid <<< '00010000')
    ) or (
  	type = 'u' and ugid in (select uid from users where uid = 8)
    )
) and perm not in (
    select perm from perm_deny_objects where object = 1 and (
	type = 'g' and ugid in (select gid from groups where tid <<< '00010000')
    ) or (
  	type = 'u' and ugid in (select uid from users where uid = 8)
    )
)


select * from perms_type where obid in (
    select id from perm_allow_objects where object in (select id from perm_objects where name like 'test%') and ( 
	type = 'g' and ugid in (select gid from groups where tid <<< '00010000')
    ) or (
  	type = 'u' and ugid in (select uid from users where uid = 8)
    )
) and perm not in (
    select perm from perm_deny_objects where object in (select id from perm_objects where name like 'test%') and (
	type = 'g' and ugid in (select gid from groups where tid <<< '00010000')
    ) or (
  	type = 'u' and ugid in (select uid from users where uid = 8)
    )
)


create unique index users_perms_indx on user_permissions(uoid);


create table perm_objects (
 obid int

select distinct(perm) from perms_type where obid in (select obid from perm_objects where 
( 
  type = 'g' and ugid in (select gid from groups where tid <<< '00010000')
) or (
  type = 'u' and ugid in (select uid from users where uid = 1)
)
)

select * from perms_type where exists (
  select obid from perm_allow_objects where (
   type = 'g' and ugid in (select gid from groups where tid <<< (
         select gtid from users where uid = 8))
     ) or (
         type = 'u' and ugid in (select uid from users where uid = 1)
     )
)
select obid from perm_allow_objects where 
( 
  type = 'g' and ugid in (select gid from groups where tid <<< '00010000')
) or (
  type = 'u' and ugid in (select uid from users where uid = 8)
)


 and not exists (
  select obid from perm_deny_objects where (
   type = 'g' and ugid in (select gid from groups where tid <<< (
         select gtid from users where uid = 8))
     ) or (
         type = 'u' and ugid in (select uid from users where uid = 1)
     )
)