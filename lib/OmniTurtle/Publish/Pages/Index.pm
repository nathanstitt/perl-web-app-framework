package OmniTurtle::Publish::Pages::Index;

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
my $VERSION = '0.4';

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    $self->{'description'}="Templates";
    return $self;
}

sub handler {
    my $self = shift;
    my ($book_id,$Omni,$path);

    $Omni = OmniTurtle->instance();

    $path = $Omni->{'request'};
warn $path;
    if ($path=~s/^(\d)+\///){
	$book_id=$1;
	if ($path=~m/^index/){
	    $self->toc($book_id,\$Omni);
	} elsif ($path=~m/^chapter(\d+)/){
	    my $chapter_id=$1;
	    if ($path=~m/^chapter\d+\/index/){
		$self->chapter($book_id,$chapter_id,\$Omni);
	    } elsif ($path=~m/^chapter\d+\/section(\d+)/){
		$self->section($book_id,$chapter_id,$1,\$Omni);
	    }
	}
    } else {
	$Omni->{'error'}->log_error
	    ('Failed to get book id from url',
	     "OmniTurtle::Publish::Pages::Index",2,1);
	return;
    }

    $Omni->template->param(
			   'URL.BASE' => '/docs',
			   'URL.SECT.DISPLAY'		       => 'section',
			   'URL.CHAP.DISPLAY'	       => 'chapter',
			   'book_id' => $book_id
			  );
}



sub toc {
    my ($self,$book_id,$Omni)=@_;
    $$Omni->{'publish'}->set_template('index');
    my $book_info=$$Omni->{'publish'}->book_info($book_id);
    my $toc=$$Omni->{'publish'}->toc($book_id);

    $$Omni->template->param(
			    'toc' => $toc
			    
			   );

    $$Omni->template->param($book_info);
}

sub section {
   my ($self,$book_id,$chapter_id,$section_id,$Omni)=@_;

    $$Omni->{'publish'}->set_template('section');
    my ($book_name,$chapter_name,$section_name,$paras)=$$Omni->{'publish'}->section($book_id,$chapter_id,$section_id);

    return if (!$paras);
    $$Omni->template->param( $$Omni->{'publish'}->next_section($book_id,$section_id) );
    $$Omni->template->param( $$Omni->{'publish'}->previous_section($book_id,$section_id) );

    $$Omni->template->param('book_name' => $book_name,
			    'chapter_name' => $chapter_name,
			    'section_name' => $section_name,
			    'paras' => $paras,
			    'chapter_id' => $chapter_id,
			   );
}

sub chapter {
    my ($self,$book_id,$chapter_id,$Omni)=@_;

    $$Omni->{'publish'}->set_template('chapter');
    my ($book_name,$chapter_name,$paras)=$$Omni->{'publish'}->chapter($book_id,$chapter_id);
    return if (!$paras);
    $$Omni->template->param( $$Omni->{'publish'}->next_chapter($book_id,$chapter_id) );
    $$Omni->template->param( $$Omni->{'publish'}->previous_chapter($book_id,$chapter_id) );

    $$Omni->template->param('book_name' => $book_name,
			    'chapter_name' => $chapter_name,
			    'paras' => $paras,

			    
			   );

}
1;
