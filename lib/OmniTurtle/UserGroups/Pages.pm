package OmniTurtle::UserGroups::Pages;

##########################################################################################
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################

use strict;
my $VERSION = '0.4';

use OmniTurtle::UserGroups::Pages::Login;

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    $self->{'pages'}->{'login'} = new OmniTurtle::UserGroups::Pages::Login;
    return $self;
}


sub handler {
    my $self = shift;
    my $Omni = OmniTurtle->instance();
 print "Content-Type: text/html\n\n";
    foreach my $module (keys %{$self->{'pages'}}){

	print "<hr>$module<hr>$Omni->{'request'}<p>";
	print  $self->{'pages'}->{$module}."<hr>";

	if ($Omni->{'request'} =~m/^\/$self->{'pages'}->{$module}/){
	    $Omni->{'request'} =~s|^/.*?/|/|;
	    $self->{'pages'}->{$module}->handler();
	}
    }


#    if ($Omni->{'request'} =~m|^/login|){
#	$self->{'pages'}->{'login'}->handler();
#    }

}

1;
