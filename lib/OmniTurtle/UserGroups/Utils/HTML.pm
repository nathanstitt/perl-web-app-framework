package OmniTurtle::UserGroups::Utils::HTML;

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

    return $self;
}

sub _add_admin_link {
  my ($self,$link,$poid) = @_;
  return "<a href=\"/user/perms?poid=$poid\">Admin</a> ".$link;
}

sub ahref {
    my ($self,$link,$poid) = @_;
    my $Omni = OmniTurtle->instance();
    my $perms = $Omni->{'perms'}->permissions($poid,$Omni->{'perms'}->uid());
    if ($perms->{'a'} || $perms->{'s'}){
	$link=$self->_add_admin_link($link,$poid);
    }
    if ($perms->{'r'} || $perms->{'w'}){
	return $link;
    } else {
	return undef;
    }
}


sub inputbox {
    my $self = shift;
    my $poid = shift;
    my(%params) = @_;
    my $Omni = OmniTurtle->instance();
    my $perms = $Omni->{'perms'}->permissions($poid,$Omni->{'perms'}->uid());
    my $form;
    if ($perms->{'w'}){
	return if (!$params{'name'});
	$form="<input type=\"text\" name=\"$params{'name'}\"";
	$form.=" value=\"$params{'value'}\"" if ($perms->{'r'});
	$form.=" size=\"$params{'size'}\"" if ($params{'size'});
	$form.=" maxsize=\"$params{'maxsize'}\"" if ($params{'maxsize'});
	$form.=">";
    } elsif ($perms->{'r'}) {
	$form=$params{'value'};
    }
    if ($perms->{'a'} || $perms->{'s'}){
	$form=$self->_add_admin_link($form,$poid);
    }
    return $form;    
}
1;
