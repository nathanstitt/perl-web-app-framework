package OmniTurtle::UserGroups::Pages::User;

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
    $self->{'description'}="User Settings";
    return $self;
}

sub handler {
    my $self = shift;

    my $Omni = OmniTurtle->instance();
    my $uid = $Omni->cgi->param('uid') || $Omni->perms->uid();
    my $login = $Omni->perms->user_login($uid);
    my %perm;
    $Omni->template->set_template('user.user');


  #  if ($q->param('grant_admin')){ $perm{'s'}=1; } else { $perm{'s'}=0; }
  #  if ($q->param('admin')){       $perm{'a'}=1; } else { $perm{'a'}=0; }
  #  if ($q->param('write')){       $perm{'w'}=1; } else { $perm{'w'}=0; }
  #  if ($q->param('read')){        $perm{'r'}=1; } else { $perm{'r'}=0; }
    if ($Omni->cgi->param('login')){
	my $password = $Omni->perms->new_user($Omni->cgi->param('gid'),$Omni->cgi->param('login'))
	    || $Omni->error->log_error("Unable to insert new group!","No Help!",1,1);
	$Omni->template->param(password => $password);
	$login = $Omni->{'cgi'}->param('login');
	$uid = $Omni->{'perms'}->uid($login);
    }
    
    if ($Omni->cgi->param('password1')){
	if ($Omni->cgi->param('password1') ne $Omni->cgi->param('password2')){
	    $Omni->template->param(password_no_matchum => 1);
	} else {
	    $Omni->perms->change_password($uid,$Omni->cgi->param('password1'));
	    $Omni->template->param(password_changed => 1);
	}
    }



    my @group = $Omni->perms->users_group($uid);

    $Omni->template->param(gid         => $group[0],
			   login       => $login,
			   uid         => $uid,
			   group_name  => $group[1],
			  );




    

 #   print "Location: /user/settings/?gid=".$Omni->cgi->param('gid')."\n\n";

}

1;
