package OmniTurtle::Template::Pages::Index;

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
    $self->{'description'}="Templates";
    return $self;
}

sub handler {
    my $self = shift;

    my $Omni = OmniTurtle->instance();
    $Omni->cgi->set_header();

    my $path = $Omni->{'request'};
    $path =~ s/^.*?index//;
 #   $Omni->template->set('/template/index');
    my @loop_data=();
    my @row=();
$Omni->template->create(1,'test34');
warn "create";
    my $templates="";#=$Omni->template->templates($path);

    foreach (keys %$templates){
	push (@loop_data,  
	      { 
	       'name'      => $_,
	       'master_id' => $templates->{$_}{'master_id'},
	       'created'   => $templates->{$_}{'created'},
	       'gid'       => $templates->{$_}{'master_id'},
	       's'         => $templates->{$_}{'s'},
	       'a'         => $templates->{$_}{'a'},
	       'r'         => $templates->{$_}{'r'},
	       'w'         => $templates->{$_}{'w'},
	      }
	     );
    }

    $Omni->template->param(path => $path);

    $Omni->template->param(templates => \@loop_data);
}

1;
