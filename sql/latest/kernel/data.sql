
--------------------------------------------------
--- create a base for our group tree
--- the default site uses branch 00 of our tree
--------------------------------------------------
insert into groups (tid,name) values ('','Master Group');

insert into groups (tid,name) values ('00','Admins');
insert into groups (tid,name) values ('01','Enuch Admins');
insert into groups (tid,name) values ('02','Normal Users');

--------------------------------------------------
--- The master user.  All power comes from here :)
--- gotta love that Judeo-Christian ethic ehh?
--  The default password is: change_me
--------------------------------------------------
insert into users (gtid,login,password) values ('','god','$1$xxpcyyE4$jYfrZnrMdNc4mVfv0SY011');

--------------------------------------------------
--- now make our 'god' a true god by giving him
-- the keys to the kingdom.
--------------------------------------------------
insert into perm_objects (tid,name) values ('','root');

insert into user_permissions (ptid,uid,permissions) values ('',1,15);

