package OmniTurtle::UserGroups::Pages::NewGroup;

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

    my %perm;
  #  if ($q->param('grant_admin')){ $perm{'s'}=1; } else { $perm{'s'}=0; }
  #  if ($q->param('admin')){       $perm{'a'}=1; } else { $perm{'a'}=0; }
  #  if ($q->param('write')){       $perm{'w'}=1; } else { $perm{'w'}=0; }
  #  if ($q->param('read')){        $perm{'r'}=1; } else { $perm{'r'}=0; }

    $Omni->perms->new_group($Omni->cgi->param('group_name'),$Omni->cgi->param('gid'))
      || $Omni->error->log_error("Unable to insert new group!","No Help!",1,1);

    print "Location: /user/settings/?gid=".$Omni->cgi->param('gid')."\n\n";

}

1;
