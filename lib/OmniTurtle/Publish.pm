package OmniTurtle::Publish;
use OmniTurtle::Publish::Pages::Index;
##########################################################################################
# Copyright 2001, Nathan Stitt.  All rights reserved.
#
# This module is free software; you can redistribute it and/or modify it
# under the terms of either:
# a) the GNU General Public License as published by the Free Software
#   Foundation; either version 2, or (at your option) any later version,
# or
# b) the "Artistic License" which comes with this module.
#
# The most recent version and docs are available at:
# http://www.stitt.org/
##########################################################################################

use strict;

my $DEBUG = 1;

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    my $Omni = OmniTurtle->instance();

    $self->{'book'}={};
    $self->{'template_set'}='default';

    $self->{'sql'}=$Omni->sql();

    $self->{'user'}=$Omni->{'user'};

    $self->{'error'}=$Omni->{'error'};

    $self->{'perms'}=$Omni->{'perms'};
    $self->{'template'}=$Omni->{'template'};
    $Omni->{'sub_handlers'}->{'publish'} = "/docs";
    $self->{'pages'}->{'index'}=new OmniTurtle::Publish::Pages::Index;
    return $self;
}



sub book_id{
    my $self = shift;
    @_ ? $self->{book_id} = shift            # modify attribute
       : $self->{book_id};                   # retrieve attribute
}

sub template_set{
    my $self = shift;
    @_ ? $self->{template_set} = shift            # modify attribute
       : $self->{template_set};                   # retrieve attribute
}

sub set_template{
    my ($self,$template)=@_;
    $self->{'template'}->set('/publishing/'.$self->template_set()."/$template");
}

sub next_section {
    my ($self,$book_id,$section_id) = @_;
    my ($sqlstmt);
    $book_id = $self->{'sql'}->quote($book_id);
    $section_id = $self->{'sql'}->quote($section_id);
    $sqlstmt="select id as next_section_id,name as next_section_name from pub_sections where id>$section_id and book_id=$book_id order by id asc limit 1";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth -> execute;
	return $sth->fetchrow_hashref;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Publish::next_section for $book_id, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub previous_section {
    my ($self,$book_id,$section_id) = @_;
    my ($sqlstmt);
    $book_id = $self->{'sql'}->quote($book_id);
    $section_id = $self->{'sql'}->quote($section_id);
    $sqlstmt="select id as previous_section_id,name as previous_section_name from pub_sections where id<$section_id and book_id=$book_id order by id desc limit 1";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth -> execute;
	return $sth->fetchrow_hashref;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Publish::previous_section for $book_id, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}



sub next_chapter {
    my ($self,$book_id,$chapter_id) = @_;
    my ($sqlstmt);
    $book_id = $self->{'sql'}->quote($book_id);
    $chapter_id = $self->{'sql'}->quote($chapter_id);
    $sqlstmt="select id as next_chapter_id,name as next_chapter_name from pub_chapters where id>$chapter_id and book_id=$book_id order by id asc limit 1";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth -> execute;
	return $sth->fetchrow_hashref;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Publish::next_chapter for $book_id, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub previous_chapter {
    my ($self,$book_id,$chapter_id) = @_;
    my ($sqlstmt);
    $book_id = $self->{'sql'}->quote($book_id);
    $chapter_id = $self->{'sql'}->quote($chapter_id);
    $sqlstmt="select id as previous_chapter_id,name as previous_chapter_name from pub_chapters where id<$chapter_id and book_id=$book_id order by id desc limit 1";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth -> execute;
	return $sth->fetchrow_hashref;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Publish::previous_chapter for $book_id, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub book_info{
    my ($self,$book_id)=@_;
    my ($sqlstmt,%templates);
    $book_id = $self->{'sql'}->quote($book_id);
    $sqlstmt=qq|select name,author_first_name,author_last_name,copyright_holder,copyright_year from pub_books where id=$book_id|;
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth -> execute;
	return $sth->fetchrow_hashref;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Publish::book_info for $book_id, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub chapter {
    my ($self,$book_id,$chapter_id) = @_;
    my ($sqlstmt,$book_name,$chapter_name,@paras);

    $book_id = $self->{'sql'}->quote($book_id);
    $chapter_id = $self->{'sql'}->quote($chapter_id);

    $sqlstmt="select name from pub_chapters where id=$chapter_id";
    $chapter_name=$self->{'sql'}->selectrow_array($sqlstmt);

    $sqlstmt="select name from pub_books where id=$book_id";
    $book_name=$self->{'sql'}->selectrow_array($sqlstmt);

    if ($chapter_name && $book_name){
	$sqlstmt="select para from pub_paragraphs where chapter_id=$chapter_id";
	if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	    $sth->execute;
	    while (my @row = $sth->fetchrow_array) {
		push (@paras,{ 'para' => $row[0] });
	    }
	    $sth->finish();
	    return ($book_name,$chapter_name,\@paras);
	} else {
	    $self->{'error'}->log_error
		('Failed to retrieve chapter',
		 "OmniTurtle::Publish::chapters for book: $book_id, chapter: $chapter_id, $sqlstmt"
		 .$self->{'sql'}->errstr,2,1);
	    return;
	}
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve chapter',
	     "OmniTurtle::Publish::toc for book: $book_id, chapter: $chapter_id, $sqlstmt"
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub section {
    my ($self,$book_id,$chapter_id,$section_id) = @_;
    my ($sqlstmt,$book_name,$chapter_name,$section_name,@paras);

    $book_id = $self->{'sql'}->quote($book_id);
    $chapter_id = $self->{'sql'}->quote($chapter_id);
    $section_id = $self->{'sql'}->quote($section_id);

    $sqlstmt="select name from pub_chapters where id=$chapter_id";
    $chapter_name=$self->{'sql'}->selectrow_array($sqlstmt);

    $sqlstmt="select name from pub_books where id=$book_id";
    $book_name=$self->{'sql'}->selectrow_array($sqlstmt);

    $sqlstmt="select name from pub_sections where id=$section_id";
    $section_name=$self->{'sql'}->selectrow_array($sqlstmt);

    if ($chapter_name && $book_name){
	$sqlstmt="select para from pub_paragraphs where section_id=$section_id";
	if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	    $sth->execute;
	    while (my @row = $sth->fetchrow_array) {
		push (@paras,{ 'para' => $row[0] });
	    }
	    $sth->finish();
	    return ($book_name,$chapter_name,$section_name,\@paras);
	} else {
	    $self->{'error'}->log_error
		('Failed to retrieve chapter',
		 "OmniTurtle::Publish::section for book: $book_id, chapter: $chapter_id, section: $section_id, $sqlstmt"
		 .$self->{'sql'}->errstr,2,1);
	    return;
	}
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve chapter',
	     "OmniTurtle::Publish::section for book: $book_id, chapter: $chapter_id, section: $section_id, $sqlstmt"
	     .$self->{'sql'}->errstr,2,1);
	return;
    }



}

sub toc{
    my ($self,$book_id) = @_;
    my ($sqlstmt,@toc,$x,$lastrow);
    $book_id = $self->{'sql'}->quote($book_id);
    $sqlstmt="
	select
	    pub_chapters.id as chapter_id,
            pub_chapters.name as chapter_name,
            pub_sections.id as section_id,
            pub_sections.name as section_name
	from
	    pub_chapters left JOIN pub_sections ON ((pub_sections.chapter_id = pub_chapters.id)  )
       where pub_chapters.book_id=$book_id
       order by pub_chapters.id";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth -> execute;
	while (my @row = $sth->fetchrow_array) {
	    if ($row[0] != $lastrow){
		push (@toc,{'chapter_id' => $row[0], 'chapter_name' => $row[1] });
	    }
	    if ($row[2] && $row[3]){
		push (@{$toc[scalar(@toc)-1]->{'sections'}},{ 'chapter_id' => $row[0],'section_id' => $row[2], 'section_name' => $row[3] });
	    }

	    $lastrow=$row[0];
	}
	$sth->finish();
	return \@toc;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve toc listing',
	     "OmniTurtle::Publis::toc for book: $book_id, $sqlstmt"
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}


1;
