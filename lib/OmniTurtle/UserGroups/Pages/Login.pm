package OmniTurtle::UserGroups::Pages::Login;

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
    $Omni->template->set_template('user.login');
    if ($Omni->cgi->param('login')){
        if ($Omni->perms->login($Omni->cgi->param('login'),$Omni->cgi->param('password'))){
	    $Omni->set_cookie();
	    print "Loged in";
	    print "Location: admin/usergroups/\n\n";
	} else {
	    $Omni->template->param(Message => "Incorrect Password!");
	}
    }
}

1;
