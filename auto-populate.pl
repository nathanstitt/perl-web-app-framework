#!/usr/bin/perl

use DBI;

$sql = DBI->connect("DBI:Pg:dbname=slashdot-ng", "nathan", "");

die "coulnd't connect" if (!$sql);

$sql->do("delete from wl_comments");

$sql->do("drop sequence wl_comments_seq");
$sql->do("create sequence wl_comments_seq");

for ($i=0;$i<30;$i++){
  @comment=`/usr/games/fortune  /usr/share/games/fortunes/perl`;
  $subj=$comment[0];
  $body=undef;
  foreach (@comment){
    $body.=$_;
  }
  if ($x++ > 4){
    $cid = "";
    $x=undef;
  }

  $subj=$sql->quote($subj);
  $body=$sql->quote($body);
  $sqlstmt="insert into wl_comments (
         tid,aid,poster,subject,body,nchildren
     ) values (
         wl_next_comment_tid('$cid'),1,1,$subj,$body,0
     )";
  $sql->do($sqlstmt) || die "couln't $sqlstmt";
  $cid = $sql->selectrow_array("select currval('wl_comments_seq')");
  $cids[$i]=$cid;
}

$sql->disconnect;

__END__
	IF thread ISNULL THEN
		RETURN ('00');
	END IF;


select max(tid) from wl_comments where tid like (
   select substring('' from 1 for (char_length('')-2)) || '%'
)

select 
			max(tid)
		from
			wl_comments

		where
			char_length(tid) > char_length('00')
		and
			char_length(tid) < (char_length('00')+3)
		and
			tid like (
	   			select substring('00' from 1 for (char_length('00')-2)) || '%'
			);



CREATE FUNCTION _b159_tree_encode_v(int) RETURNS bpchar as
   ' DECLARE 
	num0 ALIAS FOR $1;
	result text;
	num int;
     BEGIN
	result := '''';
	num := num0;
	LOOP
	   SELECT (code || result) INTO result FROM _b159_tree_encodings WHERE code_key = (num % 159);
	   num := (num / 159);
	   EXIT WHEN num = 0;
        END LOOP;
	RETURN (result);
     END;'
   language 'plpgsql';

CREATE FUNCTION next_bkey(text) RETURNS bpchar as
  ' DECLARE
       parent ALIAS for $1;
    BEGIN
       ret := select substring(parent from (char_length(parent)-1) for 2); 
RETURN (ret);
'
language 'plpgsql';

select substring('Tomfghf' from (char_length('Tomfghf')-1) for 2);  


select position('_' in '40_c1_36_45') ;

CREATE TABLE thread_lookups(
	code_key int PRIMARY KEY,
	code text
);


select wl_comments.subject,wl_comments.cid,wl_comments_parents.pid from wl_comments LEFT JOIN wl_comments_parents on wl_comments.cid = wl_comments_parents.cid

SELECT account.account_nr, domestic_po.bank_order_id
FROM account LEFT JOIN domestic_po ON account.account_nr =
domestic_po.account_nr;


SELECT wl_comments_parents.cid, table2.value
FROM table1, table2
WHERE table1.key = table2.key
UNION ALL
SELECT table1.key, NULL
FROM table1 WHERE NOT EXISTS
(SELECT table2.key FROM table2 WHERE table1.key = table2.key);



create table wl_comments_parents(
  cid integer references wl_comments(cid),
  pid integer references wl_comments(cid)
);

create table wl_comments( 
  cid integer default nextval('wl_comments_seq') primary key,
  aid integer references wl_articles(aid),
  depth int2 default 0,
  poster integer not null references users(uid),
  post_date timestamp default now(),
  subject varchar(100) not null,
  body text
);

insert into wl_comments (aid,depth,poster,subject,body) values (1,0,1,'test subj','test body');


create table wl_articles(
  aid integer default nextval('wl_articles_seq') primary key,
  rid integer not null references realms(rid),
  postedby integer not null references users(uid),
  refby integer not null references users(uid),
  post_date timestamp default now(),
  introtxt text,
  fulltxt text
);

create table wl_article_sections_xref(
  aid integer references wl_articles(aid),
  sid integer references wl_sections(sid)
);


DECLARE
	thread ALIAS for $1;
	ret text;
	return_val text;
	base text;
   BEGIN
	IF thread ISNULL THEN
		RETURN ('00');
	END IF;
	IF char_length(thread) > 2 THEN
		base := substring(thread from 0 for (char_length(thread)-1));
	ELSE
		base := '';
	END IF;
 	select 
		code
	from 
		_b159_tree_encodings
	where 
		code > (select substring(thread from (char_length(thread)) for 1)) 
	order by 
		code asc limit 1
	into ret;
	IF NOT FOUND THEN
		select
			code
		from
			_b159_tree_encodings
		where
			code > (select substring(thread from (char_length(tid)-1) for 1))
		order by
			code asc limit 1
		into ret;
		IF NOT FOUND THEN
			RAISE EXCEPTION 'to many children: %', thread;
		END IF;
		return_val := base || ret || '0';
	ELSE
		return_val := base || (select substring(thread from (char_length(thread)-1) for 1)) || ret;
	END IF;
	IF char_length(return_val) < 2 THEN
		return_val := '0' || return_val;
	END IF;
	RETURN (return_val);
   END;
