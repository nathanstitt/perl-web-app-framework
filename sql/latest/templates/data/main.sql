
insert into perm_objects  (tid,name) values ('02','templates');

--------------------------------------------------
--- / ie: The Root template
--------------------------------------------------
insert into templates_names (tid,name) values ('','');
insert into perm_objects  (tid,name) values ('0200','templates-names');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('0201','templates-text');
\i templates/data/root.sql
\i templates/data/link.sql



--------------------------------------------------
--- /users
--------------------------------------------------
insert into templates_names (tid,name) values   ('00','users');
insert into perm_objects  (tid,name) values ('020000','users');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('020100','users');
\i templates/data/users/users.sql
\i templates/data/link.sql

--------------------------------------------------
--- /users/login
--------------------------------------------------
insert into templates_names (tid,name) values   ('0000','login');
insert into perm_objects  (tid,name) values ('02000000','login');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('02010000','login');
\i templates/data/users/login.sql
\i templates/data/link.sql

--------------------------------------------------
--- /users/logout
--------------------------------------------------
insert into templates_names (tid,name) values   ('0001','logout');
insert into perm_objects  (tid,name) values ('02000001','logout');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('02010001','logout');
\i templates/data/users/logout.sql
\i templates/data/link.sql


--------------------------------------------------
--- /templates
--------------------------------------------------
insert into templates_names (tid,name) values   ('01','templates');
insert into perm_objects  (tid,name) values ('020001','templates');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('020101','templates');
\i templates/data/templates/templates.sql
\i templates/data/link.sql

--------------------------------------------------
--- /templates/list
--------------------------------------------------
insert into templates_names (tid,name) values   ('0100','list');
insert into perm_objects  (tid,name) values ('02000100','list');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('02010100','list');
\i templates/data/templates/list.sql
\i templates/data/link.sql

--------------------------------------------------
--- /templates/modify
--------------------------------------------------
insert into templates_names (tid,name) values   ('0101','modify');
insert into perm_objects  (tid,name) values ('02000101','list');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('02010101','list');
\i templates/data/templates/modify.sql
\i templates/data/link.sql


--------------------------------------------------
--- /upper-tree-branch-widget
--------------------------------------------------
insert into templates_names (tid,name) values   ('02','upper-tree-branch-widget');
insert into perm_objects  (tid,name) values ('020002','upper-tree-branch-widget');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('020102','upper-tree-branch-widget');
\i templates/data/upper-tree-branch-widget.sql
\i templates/data/link.sql

