--------------------------------------------------
--- The users table. in real use this will
--- probably have many more fields, but this is
--- all the module needs at the present.
--- Feel free to add more as nessesary
--------------------------------------------------
drop sequence users_seq;
CREATE SEQUENCE users_seq;
drop table Users;
CREATE TABLE users
(
 id integer default nextval('users_seq') primary key,
 login varchar(20) NOT NULL UNIQUE,
 password varchar(100) NOT NULL
);

--------------------------------------------------
--- group objects, this holds the group tree.
--- I'm using a combination of sets and plain 
--- parent id's here.  For more info read:
--- http://www.dbmsmag.com/9603d06.html
--------------------------------------------------
drop sequence groups_seq;
CREATE SEQUENCE groups_seq;
drop table groups;
create table groups 
( 
 id integer default nextval('groups_seq') primary key,
 parent int,
 l int,
 r int,
 name varchar(20) not null
);



--------------------------------------------------
--- the users permission objects
--------------------------------------------------
drop sequence user_permissions_seq;
create sequence user_permissions_seq;
drop table user_permissions;
create table user_permissions
(
 id integer default nextval('user_permissions_seq') primary key,
 object_id varchar(30) not null,
 user_id integer references users(id),
 permissions smallint not null
);

--------------------------------------------------
--- the groups permission objects
--------------------------------------------------
drop sequence group_permissions_seq;
create sequence group_permissions_seq;
drop table group_permissions;
create table group_permissions
(
 id integer default nextval('group_permissions_seq') primary key,
 object_id varchar(30) not null,
 group_id integer  REFERENCES groups(id),
 permissions smallint not null
);

--------------------------------------------------
--- table linking the users to the group they 
--- belong to.  A design defiency of my code
--- is that users can only belong to one group.
--------------------------------------------------
drop sequence user_to_group_mappings_seq;
create sequence user_to_group_mappings_seq;
drop table user_to_group_mappings;
create table user_to_group_mappings(
 id integer default nextval('user_to_group_mappings_seq'),
 user_id integer references Users(id),
 group_id integer references Groups(id) 
);


--------------------------------------------------
--- Various indexes to speed up stuff
--------------------------------------------------
CREATE INDEX  user_to_group_Mappings_ndx1
    ON  user_to_group_mappings(user_id);
CREATE INDEX  user_to_group_mappings_ndx2
    ON  user_to_group_mappings(group_id);

--------------------------------------------------
--- The master user.  All power comes from here :)
--- gotta love that Judeo-Christian ethic ehh?
--  The default password is: change_me
--------------------------------------------------
insert into users (login,password) values ('god','$1$xxpcyyE4$jYfrZnrMdNc4mVfv0SY011');


--------------------------------------------------
--- create a base for our group tree
--------------------------------------------------
insert into groups (parent,l,r,name) values (1,1,2,'Top');

--------------------------------------------------
--- stick our 'god' into the base of the tree.
--------------------------------------------------
insert into user_to_group_mappings (user_id, group_id) values (currval('users_seq'),1);

--------------------------------------------------
--- now make our 'god' a true god by giving him
-- the keys to the kingdom.
--------------------------------------------------
insert into user_permissions (object_id,user_id,permissions) values ('GROUP_1',currval('users_seq'),15);
