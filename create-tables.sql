 



drop sequence wl_sections_seq;

create sequence wl_sections_seq;
drop table  wl_sections;
create table wl_sections(
  sid integer default nextval('wl_sections_seq') primary key,
  owner integer not null references users(uid),
  name varchar(30) not null
);


drop sequence wl_articles_seq;
create sequence wl_articles_seq;

drop table  wl_articles;
create table wl_articles(
  aid integer default nextval('wl_articles_seq') primary key,
  rid integer not null references realms(rid),
  postedby integer not null references users(uid),
  refby integer not null references users(uid),
  post_date timestamp default now(),
  introtxt text,
  fulltxt text
);
create index wl_articles_indx on wl_articles (rid,postdate);

insert into wl_articles (rid,postedby,refby,introtxt,fulltxt) values (1,1,1,'Welcome to your new site!','Welcome!');

drop table wl_article_sections_xref;
create table wl_article_sections_xref(
  aid integer references wl_articles(aid),
  sid integer references wl_sections(sid)
);
create index wl_article_sections_xref_indx on wl_article_sections_xref (aid,sid);


drop sequence wl_comments_seq;
create sequence wl_comments_seq;
drop table wl_comments;
create table wl_comments(
  cid integer default nextval('wl_comments_seq') primary key,
  tid text not null,
  nchildren int not null default 0,
  aid integer references wl_articles(aid),
  poster integer not null references users(uid),
  post_date timestamp default now(),
  subject varchar(100) not null,
  body text
);
create unique index wl_comments_indx on wl_comments(tid);







--------------------------------------------------
--- And a little something to keep 
--  Apache::Session Happpy
--------------------------------------------------
drop table sessions;
create table sessions (
    id char(32) not null primary key,
    created_date timestamp default now(),
    a_session text
);