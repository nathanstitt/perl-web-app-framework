insert into perm_objects  (tid,name) values   ('03','publishing');

--------------------------------------------------
--- The Root publishing template
--------------------------------------------------
insert into templates_names (tid,name) values ('03','publishing');
insert into perm_objects  (tid,name) values ('0300','publishing-names');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values ('0301','publishing-text');
\i publishing/templates/root.sql
\i templates/data/link.sql

--------------------------------------------------
--- /publishing/default The default set of templates
-- each book may have a different set of templates.
--------------------------------------------------
insert into templates_names (tid,name) values  ('0300','default');
insert into perm_objects  (tid,name) values  ('030000','default');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('030100','default');
\i publishing/templates/root.sql
\i templates/data/link.sql


--------------------------------------------------
--- /publishing/default/header ie: The Book header
--------------------------------------------------
insert into templates_names (tid,name) values  ('030000','header');
insert into perm_objects  (tid,name) values  ('03000000','header');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010000','header');
\i publishing/templates/header.sql
\i templates/data/link.sql


--------------------------------------------------
--- /publishing/default/footer ie: The Book footer
--------------------------------------------------
insert into templates_names (tid,name) values  ('030001','footer');
insert into perm_objects  (tid,name) values  ('03000001','footer');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010001','footer');
\i publishing/templates/footer.sql
\i templates/data/link.sql


--------------------------------------------------
--- /publishing/default/css ie: book syle sheet
--------------------------------------------------
insert into templates_names (tid,name) values  ('030002','css');
insert into perm_objects  (tid,name) values  ('03000002','css');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010002','css');
\i publishing/templates/css.sql
\i templates/data/link.sql


--------------------------------------------------
--- /publishing/default/index main title page
--------------------------------------------------
insert into templates_names (tid,name) values  ('030003','index');
insert into perm_objects  (tid,name) values  ('03000003','index');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010003','index');
\i publishing/templates/index.sql
\i templates/data/link.sql

--------------------------------------------------
--- /publishing/default/toc Table of Contents
--------------------------------------------------
insert into templates_names (tid,name) values  ('030004','toc');
insert into perm_objects  (tid,name) values  ('03000004','toc');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010004','toc');
\i publishing/templates/toc.sql
\i templates/data/link.sql

--------------------------------------------------
--- /publishing/default/section section view pages
--------------------------------------------------
insert into templates_names (tid,name) values  ('030005','section');
insert into perm_objects  (tid,name) values  ('03000005','section');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010005','section');
\i publishing/templates/section.sql
\i templates/data/link.sql

--------------------------------------------------
--- /publishing/default/chapter whole chapter view pages
--------------------------------------------------
insert into templates_names (tid,name) values  ('030006','chapter');
insert into perm_objects  (tid,name) values  ('03000006','chapter');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010006','chapter');
\i publishing/templates/chapter.sql
\i templates/data/link.sql


--------------------------------------------------
--- /publishing/default/chapter-nav  chapter nav bar
--------------------------------------------------
insert into templates_names (tid,name) values  ('030007','chapter-nav');
insert into perm_objects  (tid,name) values  ('03000007','chapter-nav');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010007','chapter-nav');
\i publishing/templates/chapter-nav.sql
\i templates/data/link.sql

--------------------------------------------------
--- /publishing/default/section-nav  section nav bar
--------------------------------------------------
insert into templates_names (tid,name) values  ('030008','section-nav');
insert into perm_objects  (tid,name) values  ('03000008','section-nav');
\i templates/data/names_perms.sql
insert into perm_objects  (tid,name) values  ('03010008','section-nav');
\i publishing/templates/section-nav.sql
\i templates/data/link.sql
