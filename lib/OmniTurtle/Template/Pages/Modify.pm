package OmniTurtle::Template::Pages::Modify;

##########################################################################################
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################

use strict;
my $VERSION = '0.4';

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    $self->{'description'}="Modify Template";
    return $self;
}

sub handler {
    my $self = shift;
    my ($upperp,$template,$Omni,$path,@upper_links);
    $Omni = OmniTurtle->instance();

    $path = $Omni->{'request'};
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


    if ($Omni->cgi->param('template_text') && $Omni->cgi->param('text_id') ){
	$Omni->template->modify
	    ($Omni->cgi->param('text_id'),
	     $Omni->{'request'},
	     $Omni->cgi->param('template_text')
	    );
	$Omni->template->param(message => 'Template modified!');
    }

    $Omni->template->set('/templates/modify');

    $template=$Omni->template->source($Omni->{'request'});

    $Omni->template->param
      (
       'URL.TEMPLATES.LIST'			  => '/templates/index',
       'URL.TEMPLATES.MODIFY'			  => '/templates/modify',
       'upper-tree-branch'			  => \@upper_links,
       template_text				  => $$template,
       name					  => $Omni->{'request'},
       template_name				  => $Omni->{'request'},
       text_id					  => $Omni->template->text_id($Omni->{'request'}),
      );
}

1;
