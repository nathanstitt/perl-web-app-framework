begin
-- install the kernel data model
\echo --------------------------------------------------
\echo        Starting Install of Kernel Data Model
\echo --------------------------------------------------

-- the tree stuff that is used throughout the model
\i kernel/trees.sql

-- sessions stuff for Apache::Session
\i kernel/sessions.sql

-- permissions
\i kernel/permissions.sql

-- groups
\i kernel/groups.sql

-- users
\i kernel/users.sql

-- set default values
\i kernel/data.sql

\echo --------------------------------------------------
\echo     Install of Kernel Data Model Complete
\echo --------------------------------------------------
\echo
\echo
\echo
\echo --------------------------------------------------
\echo    Starting Install of Templating system
\echo --------------------------------------------------


\i templates/names.sql
\i templates/text.sql
\i templates/users.sql
\i templates/groups.sql
\i templates/perms.sql
\i templates/includes.sql
\i templates/archives.sql
\i templates/data/main.sql

\echo --------------------------------------------------
\echo     Install of Templating system Complete
\echo --------------------------------------------------


\echo --------------------------------------------------
\echo    Starting Install of Publishing Module
\echo --------------------------------------------------

\i publishing/main.sql