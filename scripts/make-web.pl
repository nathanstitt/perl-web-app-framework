#!/usr/bin/perl -w

use strict;

use DBD::Pg;
use Getopt::Std;

our $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "nas", "") || die "can't connect!";


our($opt_d,$opt_b);




__END__

create sequence paragraphs_seq;
create table paragraphs (
  id integer default nextval('books_seq') primary key,
  book_id integer references templates_text(id)
	on delete cascade 
	on update cascade,
  chapter_id integer references chapters(id)
	on delete cascade 
	on update cascade,
  section_id integer references sections(id)
	on delete cascade 
	on update cascade,
 para text
);

create sequence sections_seq;
create table sections (
  id integer default nextval('sections_seq') primary key,
  book_id integer references books(id)
	on delete cascade 
	on update cascade,
  chapter_id integer references chapters(id)
	on delete cascade 
	on update cascade,
  name varchar(45) null
);

create sequence chapters_seq;
create table chapters (
  id integer default nextval('books_seq') primary key,
  book_id integer references books(id)
	on delete cascade 
	on update cascade,
  name varchar(45) null
);
