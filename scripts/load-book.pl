#!/usr/bin/perl -w

use strict;

use DBD::Pg;
use Data::Dumper;
use XML::Parser;
our $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "nas", "") || die "can't connect!";
$dbh->{AutoCommit} = 0; # start a transaction;
#$dbh->do('delete from pub_books');

my ($section_char_count,$section_num,$sqlstmt,$has_sections,%author,$inserted_book,$bookname,%copyright,$type,@sectnums,$parabuf);

my $p=new XML::Parser(Style=>'Stream');

$p->parsefile($ARGV[0]);
$dbh->{AutoCommit} = 1; 
$dbh->disconnect;

sub StartTag {}

sub Text {
  tr/\n/ /;
  s/^\s+//;
  s/\s+$//;
  return if $_ eq "";
  $parabuf=$_;
}

sub EndTag {
    my ($expat,$eltype)=@_;
    $sqlstmt=undef;
    my $parent=@{$expat->{'Context'}}[$#{$expat->{'Context'}}];
    if ($eltype eq "para"){
	if (!$has_sections){
	    if (!$section_char_count){
		$section_num++;
		$sqlstmt="insert into pub_sections (book_id,chapter_id,name) values (currval('pub_books_seq'),currval('pub_chapters_seq'),'Section Number: $section_num')";
		if (! $main::dbh->do($sqlstmt)){
		    die  $sqlstmt.$main::dbh->errstr;
		}
		$section_char_count=1;
	    }
	    if ($section_char_count>4000){
		$section_num++;
		$sqlstmt="insert into pub_sections (book_id,chapter_id,name) values (currval('pub_books_seq'),currval('pub_chapters_seq'),'Section Number: $section_num')";
		$section_char_count=1;
	    }
	    $section_char_count+=length($parabuf);
	}
	$parabuf=$dbh->quote($parabuf);
	$sqlstmt="insert into pub_paragraphs (book_id,chapter_id,section_id,para) values (currval('pub_books_seq'),currval('pub_chapters_seq'),currval('pub_sections_seq'),$parabuf)";
    } elsif ($eltype eq "title") {
	if ($parent eq "section"){
	    $parabuf=$dbh->quote($parabuf);
	    $sqlstmt="insert into pub_sections (book_id,chapter_id,name) values (currval('pub_books_seq'),currval('pub_chapters_seq'),$parabuf)";
	    $has_sections=1;
	} elsif ($parent eq "chapter") {
	    $parabuf=$dbh->quote($parabuf);
	    $sqlstmt="insert into pub_chapters (book_id,name) values (currval('pub_books_seq'),$parabuf)";
	} elsif ($parent eq "bookinfo"){
	    $bookname=$parabuf;
	}
    } elsif ($eltype eq "firstname"){
	$author{'firstname'} = $parabuf;
    } elsif ($eltype eq "surname"){
	$author{'surname'} = $parabuf;
    } elsif ($eltype eq "year"){
	$copyright{'year'} = $parabuf;
    } elsif ($eltype eq "holder"){
	$copyright{'holder'} = $parabuf;
    }
    if (!$inserted_book){
	if ($bookname && $author{'firstname'} && $author{'surname'} && $copyright{'year'} && $copyright{'holder'}){
	    $author{'firstname'}=$dbh->quote($author{'firstname'});
	    $author{'surname'}=$dbh->quote($author{'surname'});
	    $copyright{'year'}=$dbh->quote($copyright{'year'});
	    $copyright{'holder'}=$dbh->quote($copyright{'holder'});
	    $bookname=$dbh->quote($bookname);
	    $sqlstmt="insert into pub_books 
		(name,author_first_name,author_last_name,copyright_holder,copyright_year,license)
		    values
		($bookname,$author{'firstname'},$author{'surname'},$copyright{'holder'},$copyright{'year'},'Freely ye have recieved, freely give...')";
	    $inserted_book=1;
#die $sqlstmt;
	}
    }
    if ($sqlstmt){
	if (! $dbh->do($sqlstmt)){
	    die  $sqlstmt.$dbh->errstr;
	}
    }
}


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
