package OmniTurtle::UserGroups::Pages::GroupFinder;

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
    $self->{'description'}="Find Group";
    return $self;
}


sub handler {
    my $self = shift;

    my $Omni = OmniTurtle->instance();

    my $gid = $Omni->{'cgi'}->param('gid');

    $gid=1 if (!$gid);

    my $return_url = $Omni->{'cgi'}->param('return_url');

    return 0 if (!$return_url);

    $Omni->template->set_template('user.group-finder');

    $Omni->template->param(user_name => $Omni->{'user'}->{'login'});

    $Omni->template->param('return_url' => $Omni->{'cgi'}->url_encode($return_url));

    my $select_group_url = $return_url;
    my $param_name;
    if ($Omni->{'cgi'}->param('param_name')){
	$param_name = $Omni->{'cgi'}->param('param_name');
	$Omni->template->param(param_name => $param_name);
    } else {
	$param_name = 'gid'
    }

    if ($select_group_url=~m/\?/){
	$select_group_url.="&$param_name=$gid";
    } else {
	$select_group_url.="?$param_name=$gid";
    }

    $Omni->template->param('select_group_url' => $select_group_url);


    my @loop_data=();
    my @row=();

    my $upper_groups=$Omni->perms->parent_groups($gid);
    my $group_name;
    foreach my $row (@$upper_groups) {
      push (@loop_data,  { 'gid' => $row->[0],'group_name' => $row->[1] });
    }
    $Omni->template->param(group_parents => \@loop_data);

    @loop_data=();

    my $lower_groups=$Omni->perms->children_groups($gid);
    foreach my $row (@$lower_groups) {
	push (@loop_data,  {  'gid' => $row->[0],'group_name' => $row->[1] });
    }
    $Omni->template->param(gid => $gid);

    $Omni->template->param(group_children => \@loop_data);


    
}


1;
