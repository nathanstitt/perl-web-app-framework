--------------------------------------------------
--- A little something to keep 
--  Apache::Session Happpy.  This has the column
-- created_date added as a timestamp with default
-- value now() so we can tell which sessions are old
-- and need deleted.
--------------------------------------------------
create table sessions (
    id char(32) not null primary key,
    created_date timestamp default now(),
    a_session text
);

insert into sessions (id,a_session) values ('6b9cad60a3ebc3d75b5b1b2cf2083807','BQQDAAAAAgogNmI5Y2FkNjBhM2ViYzNkNzViNWIxYjJjZjIwODM4MDcAAAALX3Nlc3Npb25faWQIgQAAAAN1aWQ=');