package OmniTurtle::UserGroups::Pages::Settings;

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
    $self->{'description'}="Settings";
    return $self;
}

sub handler {
    my $self = shift;

    my $Omni = OmniTurtle->instance();

    $Omni->template->set_template('user.settings');

    my $gid = $Omni->{'cgi'}->param('gid');

    $gid=$Omni->{'user'}->{'gid'} if (!$gid);

    $gid=1 if (!$gid);
#    return;

    $Omni->template->param(user_name => $Omni->{'user'}->{'login'} );

    my @loop_data=();
    my @row=();

    my $upper_groups=$Omni->perms->parent_groups($gid);
    my $group_name;
    foreach my $row (@$upper_groups) {
      push (@loop_data,  { 'gid' => $row->[0],'group_name' => $row->[1] });
    }

    $Omni->template->param(group_parents => \@loop_data);


    $Omni->template->param(LastGroup => "$group_name" ) if $group_name;

    @loop_data=();


    my $lower_groups=$Omni->perms->children_groups($gid);
    foreach my $row (@$lower_groups) {
	push (@loop_data,  { 'gid' => $row->[0],'group_name' => $row->[1] });
    }

    $Omni->template->param(gid => $gid);

    $Omni->template->param(group_children => \@loop_data);


    @loop_data=();
    my $users=$Omni->perms->users_in_group($gid);
    foreach my $row (@$users){
	push (@loop_data,  { 'uid' => $row->[0],'login' => $row->[1] });
    }
    $Omni->template->param(users_in_group => \@loop_data);



    my $objects=$Omni->perms->group_objects($gid);
    @loop_data=();
    foreach (keys %$objects){
	push (@loop_data,  { 'id' => $_,
			 'name' => $objects->{$_}{'name'},
			 'group_id' => $gid,
			 's' => $objects->{$_}{'s'},
			 'a' => $objects->{$_}{'a'},
			 'r' => $objects->{$_}{'r'},
			 'w' => $objects->{$_}{'w'},
		     });
    }
    $Omni->template->param(permissions => \@loop_data);


}

1;
