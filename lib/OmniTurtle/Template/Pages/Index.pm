package OmniTurtle::Template::Pages::Index;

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
    my ($upperp,$templates,$path,$npath,$Omni,@template,@upper_links);

    $Omni = OmniTurtle->instance();

    $path = $Omni->{'request'};

    if ($Omni->cgi->param('del')){
	 $Omni->template->remove_all($path);
	 $path=~s/(.*)\/(.*)/$1/;
    }

    if ($Omni->cgi->param('new')){
	 $Omni->template->create($path,$Omni->cgi->param('new'));
    }



    $Omni->template->set('/templates/list');

    $templates=$Omni->template->list($path);
    push (@upper_links,
	      {
	       'link' => "/templates/index",
	       'name' => 'Home',
	      }
	     );

    foreach (split/\//,$path){
	next if (!$_);
	$upperp.="/".$_;
	push (@upper_links,
	      {
	       'link' => '/templates/index'.$upperp,
	       'name' => $_,
	      }
	     );
    }
    if ($path!~m|/$|){
	$npath =$path."/" if ($path!~m|/$|);
    } else {
	$npath=$path;
    }
    foreach (keys %$templates){
	next if ! $_;
	push (@template,
	      {
	       'name'	    => $_,
	       'path'	    => $npath.$_,
	       'master_id'  => $templates->{$_}{'master_id'},
	       'created'    => $templates->{$_}{'created'},
	       'gid'	    => $templates->{$_}{'master_id'},
	       's'	    => $templates->{$_}{'s'},
	       'a'	    => $templates->{$_}{'a'},
	       'r'	    => $templates->{$_}{'r'},
	       'w'	    => $templates->{$_}{'w'},
	      }
	     );
    }
    $Omni->template->param(
			   'URL.TEMPLATES.LIST'		       => '/templates/index',
			   'URL.TEMPLATES.MODIFY'	       => '/templates/modify',
			   'path'			       => $path,
			   'templates'			       => \@template,
			   'upper-tree-branch'		       => \@upper_links,
			  );
}

1;
