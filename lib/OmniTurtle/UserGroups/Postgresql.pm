package OmniTurtle::UserGroups::Postgresql;

##########################################################################################
# This module contains all the datbase independant
# code for the usergroups module.
# methods that involve database specific calls
# such as joins or subselects
# should be all placed into a class that will inherit
# this class.
#
# For an example of this see
# OmniTurtle::UserGroups::Postgresql
#
# See the bottom of this file for the POD documentation.  Search for the
# string '=head'.
#
# You can run this file through either pod2man or pod2html to produce pretty
# documentation in manual or html file format (these utilities are part of the
# Perl 5 distribution).
#
##########################################################################################
#
# This is a postgresql specific access class for the UserGroups module.  It implements all the
# sql specific methods from the Generic UserGroups module in an optimized fashion for Postgresql.
#
##########################################################################################

@ISA = qw( OmniTurtle::UserGroups );

use OmniTurtle::UserGroups;

use strict;
my $VERSION = '0.5';




#####################################################
# given an object & user id returns the permissions
# the user has on that object.
####################################################
# IN: 
#    object:  the name of the object
#    uid:   the user id to enquire on
# OUT: 
#    a hash containing:
#          s, a, w, & r
#    0 on failure.
####################################################
sub permissions {
    my ($self,$object,$uid) = @_;
    my %perms;
    $uid = $self->{'user'}->{'uid'} if (!$uid);
    if ($self->{'cache'}->{$uid}->{$object}){
      return $self->{'cache'}->{$uid}->{$object};
    } else {
	my $permissions = 0;
	my $Quid = $self->{'sql'}->quote($uid);
	my $Qobject = $self->{'sql'}->quote($object);
	my $sqlstmt="select permissions($Qobject,$Quid)";
	$permissions = $self->{'sql'}->selectrow_array($sqlstmt);
	if ($self->{'sql'}->err){
	    $self->error->log_error
		('Failed to retrieve permissions on object',
		 "OmniTurtle::UserGroups::Postgresql::permissions, $sqlstmt" 
		 .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    %perms = $self->decode_permissions($permissions);
	}
	$self->{'cache'}->{$uid}->{$object}=\%perms;
	return \%perms;
    }
}

sub get_poid {
    my $self = shift;
    my $first = $self->sql->quote(shift);
    my $sqlstmt = "select pid from perm_objects where (tid >>> 
         (select tid from perm_objects where name = $first) or name = $first)";
    foreach (@_){
	my $name=$self->sql->quote($_);
	$sqlstmt.=" and (tid >>> 
         (select tid from perm_objects where name = $name) or name = $name)";
    }
    my $poid = $self->{'sql'}->selectrow_array($sqlstmt);
    if ($self->{'sql'}->err){
	$self->{'error'}->log_error
	    ('Could not retrieve group',
	     "OmniTurtle::UserGroups::Postgresql::get_poid, $sqlstmt"
	     .$self->{'sql'}->errstr,2,1);
	return;
    } else {
	return $poid;
    }
}

#####################################################
# Adds a permissions object
####################################################
# IN:
#    object: the name of the object to set.
#    parent_object:  The id of the object the new
#                    object is a child of.
# OUT:
#    the id of the new object.
####################################################
sub add_perm_object {
    my ($self,$object,$parent_object) = @_;
    if ($self->check_permission($parent_object,'a')) {
	$object = $self->{'sql'}->quote($object);
	$parent_object = $self->{'sql'}->quote($parent_object);
	my $sqlstmt = "insert into perm_objects (tid,name) values (perms_next_tid($parent_object),$object)";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->error->log_error
		('Failed to add permissions object',
		 "OmniTurtle::UserGroups::Postgresql::add_perm_object, insert into perm_objects (tid,name) values (perms_next_tid($parent_object),$object) $sqlstmt" 
		 .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    $sqlstmt = "select currval('perm_objects_seq')";
	    my $poid = $self->{'sql'}->selectrow_array($sqlstmt);
	    if (! $poid) {
		$self->error->log_error
		    ('Failed to add permissions object',
		     "OmniTurtle::UserGroups::Postgresql::add_perm_object, $sqlstmt" 
		     .$self->{'sql'}->errstr,2,1);
	    }
	    return $poid;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::Postgresql::add_perm_object $object under $parent_object",2,1);
    }
}
sub test {

    return 1;
}


#####################################################
# returns all groups that have permissions set on
# an object.
# note this does NOT return all the permissions a group
# has, as permissions may filter down from other
# groups above the the group, or from other
# objects above the current object.
####################################################
# IN:
#    poid:   the id of the permission object to
#            inquire apon. (sp?)
# OUT:
#    reference to an array containing the id & name
#    of each user
####################################################
sub group_permissions {
    my ($self,$poid) = @_;
    my $uid=$self->{'sql'}->quote($self->uid());
    $poid = $self->{'sql'}->quote($poid);
    my $sqlstmt="select perms.gpid,groups.name,groups.gid,perms.permissions, permissions(
       (select groups_perms.pid from groups_perms where groups_perms.gid = groups.gid),$uid) as users_permissions
       from group_permissions as perms,groups, groups_perms
       where groups.tid = perms.gtid and
       perms.ptid in ( select tid from perm_objects where pid=$poid)";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth->execute();
	my %perms;
	while (my @row = $sth->fetchrow_array) {
	    if ($row[4]>0) {  # only return the group if the user has at least some permissions on it.
		$perms{$row[0]}={'name'=>$row[1],'gid'=>$row[2],$self->decode_permissions($row[3])};
	    }
	}
	$sth->finish();
	return \%perms;
    } else {
	$self->{'error'}->log_error('Could not retrieve group permissions',
	     "OmniTurtle::UserGroups::Postgresql::group_permissions, $sqlstmt".$self->{'sql'}->errstr,2,1);
	return;
    }
}


sub user_permissions {
    my ($self,$poid) = @_;
    $poid = $self->{'sql'}->quote($poid);
    my $uid=$self->{'sql'}->quote($self->uid());
    my $sqlstmt="select perms.upid,users.login,users.uid,perms.permissions,permissions(
           (select groups_perms.pid from groups_perms where groups_perms.gid=
              (select groups.gid from groups where groups.tid=users.gtid)),$uid) as group_perms
           from user_permissions as perms,users 
           where users.uid = perms.uid and
           perms.ptid in ( select tid from perm_objects where pid=$poid)";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	$sth->execute();
	my %perms;
	while (my @row = $sth->fetchrow_array) {
	    if ($row[4]>0) {
		$perms{$row[0]}={'login'=>$row[1],'uid'=>$row[2],$self->decode_permissions($row[3])};
	    }
	}
	$sth->finish();
	return \%perms;
    } else {
	$self->{'error'}->log_error('Could not retrieve user permissions',"OmniTurtle::UserGroups::Postgresql::user_permissions, $sqlstmt".$self->{'sql'}->errstr,2,1);
	return;
    }
}

####################################################
# returns the group a user belongs to
####################################################
# IN:
#    OPTIONAL uid: the user id to lookup
# OUT:
#    an array containing the id and
#    name of the  group.
####################################################
sub group {
    my ($self,$uid) = @_;
    $uid=$self->{'sql'}->quote($self->uid()) if (!$uid);
    $uid = $self->{'sql'}->quote($uid);
    my $sqlstmt="select gid,name from groups where tid 
               = (select gtid from users where uid = $uid)";
    my @group = $self->{'sql'}->selectrow_array($sqlstmt);
    if ($self->{'sql'}->err){
	$self->{'error'}->log_error
	    ('Could not retrieve group'
	     ,"OmniTurtle::UserGroups::Postgresql::group, $sqlstmt".
	     $self->{'sql'}->errstr,2,1);
	return;
    } else {
	return @group;
    }
}

sub gid {
    my ($self,$uid) = @_;
    return ($self->group($uid))[0];
}

sub gtid {
    my ($self,$uid) = @_;
    $uid=$self->{'sql'}->quote($self->uid()) if (!$uid);
    $uid = $self->{'sql'}->quote($uid);
    my $sqlstmt="select gtid from users where uid = $uid";
    my $gtid = $self->{'sql'}->selectrow_array($sqlstmt);
    if ($self->{'sql'}->err){
	$self->{'error'}->log_error
	    ('Could not retrieve group'
	     ,"OmniTurtle::UserGroups::Postgresql::gtid, $sqlstmt".
	     $self->{'sql'}->errstr,2,1);
	return;
    } else {
	return $gtid;
    }
}

#####################################################
# returns a reference to an alpabetically sorted array
# containing the users in a group.
####################################################
# IN:
#    OPTIONAL uid: the user id to lookup
# OUT:
#    reference to an array containing the id & login
#    of each user
####################################################
sub users_in_group {
    my ($self,$gid) = @_;
    my $uid=$self->uid();
    $gid = $self->gid($uid) if (!$gid);
    $uid=$self->{'sql'}->quote($uid);
    $gid=$self->sql->quote($gid);
    my $sqlstmt="select uid,login from users where gtid in (
                   select tid from groups where gid = $gid and 
                      permissions((select pid from groups_perms where gid=$gid),$uid) > 0
                            ) order by login";
    if ( my $sth = $self->sql->prepare ($sqlstmt) ){
	$sth->execute;
	return $sth->fetchall_arrayref;
    } else {
	$self->{'error'}->log_error('Could not retrieve users in group',"OmniTurtle::UserGroups::Postgresql::user_in_group, $sqlstmt".$self->{'sql'}->errstr,2,1);
    }
}


#####################################################
# returns a reference to an alpabetically sorted array
# containing the permissions object under a level.
####################################################
# IN:
#    object: the user object to lookup objects under.
# OUT:
#    reference to an array containing the id & name
#    of each object
####################################################
sub children_objects {
    my ($self,$pid) = @_;
    return undef  if (!$pid);
    my $uid=$self->uid();
    $pid=$self->sql->quote($pid);
    my $sqlstmt="select pid,name from perm_objects where  tid >!> (select tid from perm_objects where pid = $pid) and permissions(pid,$uid)>0 order by name";
    if ( my $sth = $self->sql->prepare ($sqlstmt) ){
	$sth -> execute;
	return $sth->fetchall_arrayref;
    } else {
	$self->{'error'}->log_error('Could not retrieve permission objects',"OmniTurtle::UserGroups::Postgresql::children_objects, $sqlstmt".$self->{'sql'}->errstr,2,1);
    }
}


#####################################################
# returns a reference to an array
# containing groups above the group up to & inc.
# the group to user belongs to.
####################################################
# IN: 
#    gid: the group to start at.
# OUT:
#    reference to an array containing the id & name
#    of each group
####################################################
sub parent_groups {
    my ($self,$gid) = @_;
    my $uid=$self->uid();
    $gid = $self->gid($uid) if (!$gid);
    $uid=$self->{'sql'}->quote($uid);
    $gid=$self->sql->quote($gid);
    my $sqlstmt = "select gid,name from groups where (gid = $gid or tid <<< (select tid from groups where gid = $gid)) and permissions((select groups_perms.pid from groups_perms where groups_perms.gid=groups.gid),$uid)>0 order by tid";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	$sth -> execute;
	return $sth->fetchall_arrayref;
    } else {
	$self->{'error'}->log_error('Could not retrieve parent groups',"OmniTurtle::UserGroups::Postgresql::parent_groups, $sqlstmt".$self->{'sql'}->errstr,2,1);
    }
}

#####################################################
# returns a reference to an array
# containing objects that are above the object
# up to & inc the object queried.
####################################################
# IN:
#    object: the name of the object to start at.
# OUT:
#    reference to an array containing the id & name
#    of each object
####################################################
sub parent_objects {
    my ($self,$pid) = @_;
    my $uid=$self->uid();
    $uid=$self->{'sql'}->quote($uid);
    $pid='root' if (!$pid); #  if not passed an object, assume they want to take it from the top
    $pid=$self->{'sql'}->quote($pid);
    my $sqlstmt="select pid,name from perm_objects where (pid = $pid or tid <<< (select perm_objects.tid from perm_objects where perm_objects.pid = $pid)) and permissions(perm_objects.pid,$uid)>0 order by tid";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	$sth -> execute;
	return $sth->fetchall_arrayref;
    } else {
	$self->{'error'}->log_error('Could not retrieve parent objects',"OmniTurtle::UserGroups::Postgresql::parent_objects, $sqlstmt".$self->{'sql'}->errstr,2,1);
    }
}


#####################################################
# returns a reference to an array
# containing groups below the group
####################################################
# IN: 
#    gid: the group to start at.
# OUT: 
#    reference to an array containing the id & name
#    of each group
####################################################
sub children_groups {
    my ($self,$gid) = @_;
    my $uid=$self->uid();
    $gid = $self->gid($uid) if (!$gid);
    $uid=$self->{'sql'}->quote($uid);
    $gid=$self->sql->quote($gid);
    my $sqlstmt = "select groups.gid,groups.name from groups where tid >!> (select tid from groups where gid = $gid) and permissions((select groups_perms.pid from groups_perms where groups_perms.gid=groups.gid),$uid) > 0 order by tid";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth->execute();
	return $sth->fetchall_arrayref;
    } else {
	$self->{'error'}->log_error('Could not retrieve children groups',"OmniTurtle::UserGroups::Postgresql::children_groups, $sqlstmt".$self->{'sql'}->errstr,2,1);
    }
}
####################################################
#  returns all groups below the current group
#####################################################
# IN: 
#    gid:  the gid to start from
# OUT:
#   a database handle, should be a hash ref. FIXME
####################################################
sub all_children_groups {
    my ($self,$gid) = @_;
    my $uid=$self->uid();
    $gid = $self->gid($uid) if (!$gid);
    $uid=$self->{'sql'}->quote($uid);
    $gid=$self->sql->quote($gid);
    my $sqlstmt="select gid,name from groups where tid >>> (select tid from groups where gid = $gid) and permissions((select groups_perms.pid from groups_perms where groups_perms.gid=groups.gid),$uid) > 0 order by tid";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	$sth->execute();
	return $sth->fetchall_arrayref;
    } else {
	$self->{'error'}->log_error('Could not retrieve children groups',"OmniTurtle::UserGroups::Postgresql::all_children_groups, $sqlstmt".$self->{'sql'}->errstr,2,1);
    }
}

####################################################
#  I use a variation on unix perms here.. I'm not
#  sure if this is the best approach,
#  and am open to suggestions
#####################################################
# 8 Grant Admin
# 4 Admin
# 2 Write
# 1 Read
####################################################
sub new_group {
    my ($self,$group_name,$gid,$perms) = @_;
    return if (!$group_name);
    my $perm=$self->_encode_permissions($perms);
    my $uid=$self->uid();
    $gid = $self->gid($uid) if (!$gid);
    $uid=$self->{'sql'}->quote($uid);
    $group_name = $self->sql->quote($group_name);
    my $sqlstmt="select permissions(groups_perms.pid,$uid) from groups_perms where groups_perms.gid=$gid";
    my $permissions = $self->{'sql'}->selectrow_array($sqlstmt);
    my %perms = $self->decode_permissions($permissions);
    if ($perms{'w'}) {
	my @sqlstmt=(
		     "insert into groups (
                          tid,rid,name
                      ) values ( 
                          groups_next_tid('$gid'),1,$group_name
                      )",
                      "insert into perm_objects (tid,name) values 
                          (perms_next_tid((select pid from perm_objects where name='groups')),$group_name)",
                      "insert into groups_perms (gid,pid) values 
                          ((select currval('groups_seq')),(select currval('perm_objects_seq')))");
	eval {
	    $self->sql->{AutoCommit} = 0; # start a transaction;
	    foreach (@sqlstmt) {
		if ( ! $self->{'sql'}->do($_)){
		    $self->error->log_error('Could not create group!',
				"OmniTurtle::UserGroups::Postgresql::new_group,\n$_" .$self->{'sql'}->errstr,2,1);
		    exit;
		}
	    }
	};
	if( $@ ) {
	    $self->{'sql'}->rollback(); #just die if rollback is failing
	    $self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
	    return;
	} else {
	    $self->{'sql'}->commit; # commit the transaction
	    $self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
	    return 1;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::Postgresql::new_group,adding $group_name under $gid failed",2,1);
    }
}

####################################################
#  Create a user.
#####################################################
# IN:
#   gid:  the group to plop them in
#   login:  the login to give them
# OUT:
#   1 on sucess
#   0 on failure
####################################################
sub new_user {
    my ($self,$gid,$login) = @_;
    my $uid=$self->uid();
    $gid=$self->gid($uid) if (!$gid);
    $gid=$self->{'sql'}->quote($gid);
    $login=$self->{'sql'}->quote($login);
    my $sqlstmt="select permissions(groups_perms.pid,$uid) from groups_perms where groups_perms.gid=$gid";
    my $permissions = $self->{'sql'}->selectrow_array($sqlstmt);
    my %perms = $self->decode_permissions($permissions);
    if ($perms{'a'}) {
	my $password = $self->_rand_password();
	my $crypted_password = $self->{'sql'}->quote($self->unix_md5_crypt($password,$self->_make_salt()));
	my $sqlstmt=
	  "insert into users (gtid,login,password) values 
          ((select tid from groups where gid = $gid),$login,$crypted_password)";
	eval {
	    $self->{'sql'}->{AutoCommit} = 0; # start a transaction;
	    $self->{'sql'}->do($sqlstmt);
	};
	if( $@ ) {
	    $self->{'sql'}->rollback(); #just die if rollback is failing
	    $self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
	    $self->error->log_error
	      ("Couldn't create user!",
	       "OmniTurtle::UserGroups::Postgresql::new_user, $sqlstmt".
	       $self->sql->errstr."Transaction has been rolled back...",1,2);
	    return;
	} else {
	    $self->{'sql'}->commit; # commit the transaction
	    $self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
	    return $password;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::Postgresql::new_user,adding $login in group $gid failed",2,1);
    }
}

1;

__END__

=head1 NAME

UserGroups::Generic - Generic Database interface to the UserGroups module.

=head1 SYNOPSIS

 use UserGroups::Generic;
 my $User = new UserGroups::Generic();

 if ($User->check_permission('TEST_OBJECT'),'r'){
    print "You have premission to read this!";
 }

=head1 DESCRIPTION

This module is a generic data interface for the UserGroups module. It I<should> support any database that implements the core of the SQL standard. I've tested it on Postgresql and Oracle 8i. Sorry, MySQL fans, but that leaves you out in the cold untill MySQL gets subselects and transactions that are supported by DBI.

For more information and examples on all the methods provided, see the UserGroups pod.

=head1 SEE ALSO

L<OmniTurtle::UserGroups>

=head1 AUTHOR INFORMATION

Copyright 2000, Nathan Stitt.  All rights reserved.  

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself.

Address bug reports and comments to: nathan@stitt.org http://www.stitt.org

=cut
