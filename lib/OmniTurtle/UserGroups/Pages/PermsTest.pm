package OmniTurtle::UserGroups::Pages::PermsTest;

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
    $self->{'description'}="Login";
    return $self;
}


sub handler {
    my $self = shift;
    my $Omni = OmniTurtle->instance();
    $Omni->template->set_template('user.permstest');
    $Omni->template->param(login => $Omni->perms->user_login());
  
    $Omni->template->param(oneday_perm => '/root/auction/postitem/oneday');
    $Omni->template->param(oneday => 
         $Omni->perms->{'utils'}->ahref("<a href=\"test\">test</a>",
	       $Omni->perms->get_poid('root','auction','postitem','oneday')
				       ));

    $Omni->template->param(editdescrip_perm => '/root/catalog/edit-descrip');
    $Omni->template->param(editdescrip => 
         $Omni->perms->{'utils'}->ahref("<a href=\"test\">test</a>",
	       $Omni->perms->get_poid('root','catalog','edit-descrip')
				       ));


    $Omni->template->param(form_perm => '/root/catalog/specials');
    $Omni->template->param(form => 
	 $Omni->perms->{'utils'}->inputbox
		($Omni->perms->get_poid('root','catalog','specials'),
			    'name'    => 'doit',
			    'value'   => 'You can read this',
			    'size'    => 25,
			    'maxsize' => 20,
			  ));
}


1;
