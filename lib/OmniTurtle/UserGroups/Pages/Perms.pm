\package OmniTurtle::UserGroups::Pages::Perms;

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
    $self->{'description'}="Permissions";
    return $self;
}


sub handler {
    my $self = shift;

    my $Omni = OmniTurtle->instance();

    my $poid = $Omni->{'cgi'}->param('poid');

    $poid=1 if (!$poid);
    if ($Omni->{'cgi'}->param('del')) {
	if ($Omni->{'cgi'}->param('t') eq 'g'){
	    $Omni->perms->delete_group_permission($Omni->{'cgi'}->param('del'),$poid);
	} elsif ($Omni->{'cgi'}->param('t') eq 'u') {
	    $Omni->perms->delete_user_permission($Omni->{'cgi'}->param('del'),$poid);
	}
    }


    if ($Omni->{'cgi'}->param('new_object')){
	$Omni->perms->add_perm_object($Omni->{'cgi'}->param('new_object'),$Omni->{'cgi'}->param('poid'));
    }

    if ($Omni->{'cgi'}->param('new_group')){
	$Omni->perms->add_group_perm_object($poid,$Omni->{'cgi'}->param('new_group'));
    }

    if ($Omni->{'cgi'}->param('new_user')){
	$Omni->perms->add_user_perm_object($poid,$Omni->{'cgi'}->param('new_user'));
    }

    if ($Omni->{'cgi'}->param('p') ) {
	if ($Omni->{'cgi'}->param('t') eq 'g'){
	    if ($Omni->{'cgi'}->param('op') == 1){
		$Omni->perms->add_group_permission($Omni->{'cgi'}->param('pid'),$poid,$Omni->{'cgi'}->param('p'));
	    } else {
		$Omni->perms->remove_group_permission($Omni->{'cgi'}->param('pid'),$poid,$Omni->{'cgi'}->param('p'));
	    }
	} elsif ($Omni->{'cgi'}->param('t') eq 'u'){
	    if ($Omni->{'cgi'}->param('op') == 1){
		$Omni->perms->add_user_permission($Omni->{'cgi'}->param('pid'),$poid,$Omni->{'cgi'}->param('p'));
	    } else {
		$Omni->perms->remove_user_permission($Omni->{'cgi'}->param('pid'),$poid,$Omni->{'cgi'}->param('p'));
	    }
	}
    }
    $Omni->template->set_template('user.perms');
    $Omni->template->param(poid => $poid);
    $Omni->template->param(user_name => $Omni->{'user'}->{'login'});

    my $return_url="/user/perms?return_url=".$Omni->{'cgi'}->url_encode("/user/perms?poid=$poid");

    $Omni->template->param('add_group_url' => "/user/group-finder?param_name=new_group&return_url=".$Omni->{'cgi'}->url_encode("/user/perms?poid=$poid"));

    $Omni->template->param('add_user_url' => "/user/find-user?param_name=new_user&return_url=".$Omni->{'cgi'}->url_encode("/user/perms?poid=$poid"));


    my @loop_data=();
    my @row=();

    my $objects=$Omni->perms->parent_objects($poid);
    my $object_name = undef;
    foreach my $row (@$objects) {
      push (@loop_data,  {
			  'poid' => $row->[0],
			  'object' => $row->[1]
			 });
	    $object_name =  $row->[1];
    }
    $Omni->template->param(parent_objects => \@loop_data);
    $Omni->template->param(object_name => $object_name);

    @loop_data=();

    $objects=$Omni->perms->children_objects($poid);
    foreach my $row (@$objects){
	next if (($row->[0] == 1) && ($poid == 1));
	push (@loop_data,  { 
			    'poid' => $row->[0],
			    'object' => $row->[1]
			   });
    }
    $Omni->template->param(children_objects => \@loop_data);

    @loop_data=();
    $objects=$Omni->perms->group_permissions($poid);
    foreach (keys %$objects){
	push (@loop_data,  { 
			    'pid'   => $_,
			    'group' => $objects->{$_}{'name'},
			    'poid'  => $poid,
			    'gid'   => $objects->{$_}{'gid'},
			    's'     => $objects->{$_}{'s'},
			    'a'     => $objects->{$_}{'a'},
			    'r'     => $objects->{$_}{'r'},
			    'w'     => $objects->{$_}{'w'},
			   });
    }
    $Omni->template->param(group_perms => \@loop_data);


    @loop_data=();
    $objects=$Omni->perms->user_permissions($poid);
    foreach (keys %$objects){
	push (@loop_data,  { 'pid'   => $_,
			     'login' => $objects->{$_}{'login'},
			     'poid'  => $poid,
			     'uid'   => $objects->{$_}{'uid'},
			     's'     => $objects->{$_}{'s'},
			     'a'     => $objects->{$_}{'a'},
			     'r'     => $objects->{$_}{'r'},
			     'w'     => $objects->{$_}{'w'},
			   });
    }
    $Omni->template->param(user_perms => \@loop_data);


}


1;
