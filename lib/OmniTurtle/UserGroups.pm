package OmniTurtle::UserGroups;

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
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################


@ISA = qw(Crypt::PasswdMD5);
use Crypt::PasswdMD5;
use OmniTurtle::UserGroups::Pages::Groups;
use OmniTurtle::UserGroups::Pages::NewGroup;
use OmniTurtle::UserGroups::Pages::PermsTest;
use OmniTurtle::UserGroups::Pages::Perms;
use OmniTurtle::UserGroups::Pages::User;
use OmniTurtle::UserGroups::Pages::GroupFinder;
use OmniTurtle::UserGroups::Pages::UserFinder;
use OmniTurtle::UserGroups::Utils::HTML;
use strict;
my $VERSION = '0.4';

sub new {
    my $pkg = shift;

    my $class = ref( $pkg ) || $pkg;

    my $self = bless( {}, $class );

    my $Omni = OmniTurtle->instance();

    $Omni->{'sub_handlers'}->{'perms'} = "/users";

    $self->{'pages'}->{'login'}=new OmniTurtle::UserGroups::Pages::Login;
    $self->{'pages'}->{'groups'}=new OmniTurtle::UserGroups::Pages::Groups;
    $self->{'pages'}->{'newgroup'}=new OmniTurtle::UserGroups::Pages::NewGroup;
    $self->{'pages'}->{'user'}=new OmniTurtle::UserGroups::Pages::User;
    $self->{'pages'}->{'test'}=new OmniTurtle::UserGroups::Pages::PermsTest;
    $self->{'pages'}->{'perms'}=new OmniTurtle::UserGroups::Pages::Perms;
    $self->{'pages'}->{'group-finder'}=new OmniTurtle::UserGroups::Pages::GroupFinder;
    $self->{'pages'}->{'find-user'}=new OmniTurtle::UserGroups::Pages::UserFinder;
    $self->{'utils'} = new OmniTurtle::UserGroups::Utils::HTML;

    $self->{'sql'}=$Omni->sql();

    $self->{'user'}=$Omni->{'user'};

    $self->{'error'}=$Omni->{'error'};

    return $self;
}


sub sql 	{ return $_[0]->{'sql'};      }
sub error       { return $_[0]->{'error'};    }


####################################################
# check for a permission on an object.
####################################################
# IN:
#    object:    the name of the object 
#    type:      the permission to check s,a,w or r
#    uid:       the user id to enquire on
# OUT:
#    a hash containing:
#    1 = has permission
#    0 = lacks permission
####################################################
sub check_permission {
    my ($self,$object,$type,$uid) = @_;
    $uid = $self->{'user'}->{'uid'} if (!$uid);
    my $perm_hash = $self->permissions($object,$uid);
    return $perm_hash->{$type};
}

#####################################################
# attempt to login a user
#####################################################
# IN:
#    user:  the users login
#    password:  the password
#    realm:  currently unused
# OUT:
#   1 on success
#   0 on failure
#####################################################
sub login {
    my ($self,$user,$password,$realm) = @_;
    my $uid = $self->_check_password($user,$password,$realm);
    if ($uid){
       	$self->{'user'}->{'login'}=$user;
	$self->{'user'}->{'uid'}=$uid;
	$self->{'user'}->{'logon_time'}=time;
	return 1;
    } else {
	return;
    }
}



#####################################################
# adds permissions to an object for a user.  The
# permissions will be set to none.
#####################################################
# IN:
#    pid:   the permission object's id
#    uid:      the user id to set permissions for
# OUT:
#    1 on success
#    0 on failure.
#####################################################
sub add_user_perm_object {
    my ($self,$poid,$uid) = @_;
    if ($self->check_permission($poid,'a')) {
	$poid=$self->{'sql'}->quote($poid);
	$uid=$self->{'sql'}->quote($uid);
	my $sqlstmt="insert into user_permissions (ptid,uid,permissions) values (
                        (select tid from perm_objects where pid=$poid),$uid,0)";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->error->log_error
	      ('Failed to add permissions for user on object',
	       "OmniTurtle::UserGroups::add_user_perm_object, $sqlstmt" .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    return 1;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::add_user_perm_object on $poid for $uid",2,1);
	return;
    }
}


#####################################################
# adds permissions to an object for a group.  The
# permissions will be set to none.
#####################################################
# IN:
#    pid:   the permission object's id
#    gid:   the group id to set permissions for

# OUT:
#    1 on success
#    0 on failure.
#####################################################
sub add_group_perm_object {
    my ($self,$poid,$gid) = @_;
    if ($self->check_permission($poid,'a')) {
	$poid=$self->{'sql'}->quote($poid);
	$gid=$self->{'sql'}->quote($gid);
	my $sqlstmt="insert into group_permissions (ptid,gtid,permissions) values (
                        (select tid from perm_objects where pid = $poid),
                        (select tid from groups where gid = $gid),
                        0)";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->error->log_error
	      ('Failed to add permissions for group on object',
	       "OmniTurtle::UserGroups::add_group_perm_object, $sqlstmt" .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    return 1;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::add_group_perm_object on $poid for $gid",2,1);
	return;
    }
}
#####################################################
# deletes all permissions to an object for a group.
#####################################################
# IN:
#    pid:   the permission object's id
# OUT:
#    1 on success
#    0 on failure.
#####################################################
sub delete_group_permission {
    my ($self,$pid,$poid) = @_;
    if ($self->check_permission($poid,'a')){
	$poid=$self->{'sql'}->quote($poid);
	$pid=$self->{'sql'}->quote($pid);
	my $sqlstmt="delete from group_permissions where gpid = $pid and 
              ptid=(select tid from perm_objects where pid=$poid)";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->error->log_error
	      ('Failed to set permissions on object',
	       "OmniTurtle::UserGroups::delete_group_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    return 1;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::delete_group_permission $pid",2,1);
	return;
    }
}
#####################################################
# deletes all permissions to an object for a user.
#####################################################
# IN:
#    pid:   the permission object's id
# OUT:
#    1 on success
#    0 on failure.
#####################################################
sub delete_user_permission {
    my ($self,$pid,$poid) = @_;
    if ($self->check_permission($poid,'a')){
	$poid=$self->{'sql'}->quote($poid);
	$pid=$self->{'sql'}->quote($pid);
	my $sqlstmt="delete from user_permissions where upid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->error->log_error
	      ('Failed to set permissions on object',
		"OmniTurtle::UserGroups::delete_user_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    return 1;
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::delete_user_permission $poid",2,1);
	return;
    }
}


###############################################
# The below subroutines are used for adding,
# modifying and deleteing permissions from
# users and groups. 
###############################################
sub add_group_permission {
    my ($self,$pid,$poid,$perm) = @_;
    if ( 
	(($perm eq 'g' || $perm eq 'a') && $self->check_permission($poid,'g')) 
	|| 
	($self->check_permission($poid,$perm) && $self->check_permission($poid,'a'))
       ){
	$pid=$self->{'sql'}->quote($pid);
	$poid=$self->{'sql'}->quote($poid);
	my $sqlstmt="select permissions from group_permissions where gpid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	my $perms=$self->{'sql'}->selectrow_array($sqlstmt);
	if ($perms eq undef){
	    $self->error->log_error
	      ('Failed to set permissions on object'
	       ,"OmniTurtle::UserGroups::add_group_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    $sqlstmt="update group_permissions set permissions = ".$self->_add_permission($perms,$perm).
	      " where gpid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->error->log_error
		  ('Failed to set permissions on object',
		   "OmniTurtle::UserGroups::add_group_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
		return;
	    } else {
		return 1;
	    }
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::add_group_permission $perm on $poid",2,1);
	return;
    }
}

sub remove_group_permission {
    my ($self,$pid,$poid,$perm) = @_;
    if ($self->check_permission($poid,$perm) && $self->check_permission($poid,'a')) {
	$pid=$self->{'sql'}->quote($pid);
	$poid=$self->{'sql'}->quote($poid);
	my $sqlstmt="select permissions from group_permissions where gpid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	my $perms=$self->{'sql'}->selectrow_array($sqlstmt);
	if ($perms eq undef){
	    $self->error->log_error
	      ('Failed to set permissions on object',
	       "OmniTurtle::UserGroups::remove_group_permission, $sqlstmt" 
	       .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    $sqlstmt="update group_permissions set permissions = "
	      .$self->_remove_permission($perms,$perm)." where gpid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->error->log_error('Failed to set permissions on object',"OmniTurtle::UserGroups::remove_group_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
		return;
	    } else {
		return 1;
	    }
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::remove_group_permission $perm on $pid",2,1);
	return;
    }
}



sub add_user_permission {
    my ($self,$pid,$poid,$perm) = @_;
    if ($self->check_permission($poid,$perm) && $self->check_permission($poid,'a')) {
	$pid=$self->{'sql'}->quote($pid);
	$poid=$self->{'sql'}->quote($poid);
	my $sqlstmt="select permissions from user_permissions where upid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	my $perms=$self->{'sql'}->selectrow_array($sqlstmt);
	if ($perms eq undef){
	    $self->error->log_error
	      ('Failed to set permissions on object',
	       "OmniTurtle::UserGroups::add_user_permission, $sqlstmt" 
	       .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    $sqlstmt="update user_permissions set permissions = "
	      .$self->_add_permission($perms,$perm)." where upid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->error->log_error
		  ('Failed to set permissions on object',
		   "OmniTurtle::UserGroups::add_user_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
		return;
	    } else {
		return 1;
	    }
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::add_user_permission $perm on $pid",2,1);
	return;
    }
}

sub remove_user_permission {
    my ($self,$pid,$poid,$perm) = @_;
    if ($self->check_permission($pid,$perm) && $self->check_permission($pid,'a')) {
	$pid=$self->{'sql'}->quote($pid);
	$poid=$self->{'sql'}->quote($poid);
	my $sqlstmt="select permissions from user_permissions where upid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	my $perms=$self->{'sql'}->selectrow_array($sqlstmt);
	if ($perms eq undef){
	    $self->error->log_error
	      ('Failed to set permissions on object',
	       "OmniTurtle::UserGroups::remove_user_permission, $sqlstmt" 
	       .$self->{'sql'}->errstr,2,1);
	    return;
	} else {
	    $sqlstmt="update user_permissions set permissions = "
	      .$self->_remove_permission($perms,$perm)." where upid = $pid and
              ptid=(select tid from perm_objects where pid=$poid)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->error->log_error
		  ('Failed to set permissions on object',
		   "OmniTurtle::UserGroups::remove_user_permission, $sqlstmt" .$self->{'sql'}->errstr,2,1);
		return;
	    } else {
		return 1;
	    }
	}
    } else {
	$self->error->log_error
	  ('Access Denied',"OmniTurtle::UserGroups::remove_user_permission $perm on $pid",2,1);
	return;
    } 
}


#####################################################
# returns all objects that a user has
# permissions explicitly set on
# note this does NOT return all the permissions a user
# has, as permissions may filter down from other
# groups above the user.
####################################################
# IN:  
#    uid:   the user id to enquire on
# OUT: 
#    a hash refernece containing:
#         id of perm, name of perm, s, a, w, & r
#    0 on failure.
####################################################
sub users_objects{
    my ($self,$uid) = @_;
    $uid = $self->{'user'}->{'uid'} if (!$uid);
    $uid = $self->{'sql'}->quote($uid);
    my $sqlstmt = "select id,object,permissions from user_permissions where uid = $uid";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth->execute();
	my %perms;
	while (my @row = $sth->fetchrow_array) {
	    $perms{$row[0]}={'name'=>$row[1],$self->_decode_permissions($row[2])};
	}
	$sth->finish();
	return \%perms;
    } else {
	$self->error->log_error('Failed to retrieve user information on object',"OmniTurtle::UserGroups::users_objects, $sqlstmt" .$self->{'sql'}->errstr,2,1);
	return;
    }
}


#####################################################
# returns all objects that a group has
# permissions explicitly set on
# note this does NOT return all the permissions a group
# has, as permissions may filter down from other
# groups above the the group.
####################################################
# IN:  
#    gid:   the group id to enquire on
# OUT: 
#    a hash refernece containing:
#         id of perm, name of perm, s, a, w, & r
#    0 on failure.
####################################################
sub group_objects{
    my ($self,$gid) = @_;
    $gid = $self->{'sql'}->quote($gid);
    my $sqlstmt="select gid,object_id,permissions from group_permissions where gid = $gid";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ){
	$sth->execute();
	my %perms;
	while (my @row = $sth->fetchrow_array) {
	    $perms{$row[0]}={'name'=>$row[1],$self->_decode_permissions($row[2])};
	}
	$sth->finish();
	return \%perms;
    } else {
	$self->error->log_error('Failed to retrieve group information on object',"OmniTurtle::UserGroups::group_objects, $sqlstmt" .$self->{'sql'}->errstr,2,1);
    }
}

#####################################################
# returns a user id of either the current user or
# the id corresponding to a login.
####################################################
# IN: 
#    OPTIONAL login: the user login to lookup
# OUT: 
#    uid: either the uid of the user login
#             or the uid of the current user.
#    0 on failure
####################################################
sub uid {
    my ($self,$login) = @_;
    my $uid=undef;
    if (!$login){
	$uid = $self->{'user'}->{'uid'};
    } else {
	if ($self->{'user'}->{'login'} eq $login ) {
	    $uid = $self->{'user'}->{'uid'};
	} else {
	    $login=$self->{'sql'}->quote($login);
	    my $sqlstmt="select id from users where login=$login";
	    $uid = $self->{'sql'}->selectrow_array($sqlstmt) ||
		$self->error->log_error
		  ('Failed to find user id',"OmniTurtle::UserGroups::uid, $sqlstmt" 
		   .$self->{'sql'}->errstr,2,1);
	}
    }
    return $uid;
}


#####################################################
# returns a user login of either the current user or
# the login corresponding to an id.
####################################################
# IN: 
#    OPTIONAL uid: the user id to lookup
# OUT: 
#    login: either the login of the user id
#             or the login of the current user.
#    0 on failure
####################################################
sub user_login {
    my ($self,$uid) = @_;
    my $login = undef;

    if (!$uid){
	$login = $self->{'user'}->{'login'};
    } else {
	if ($self->{'user'}->{'uid'} eq $uid) {
	    $login = $self->{'user'}->{'login'};
	} else {
	    my $sqlstmt="select login from users where uid=$uid";
	    $login = $self->{'sql'}->selectrow_array("select login from users where uid=$uid") || 
	      $self->error->log_error
		('Failed to find user login',"OmniTurtle::UserGroups::user_login, $sqlstmt"
		 .$self->{'sql'}->errstr,2,1);
	}
    }
    return $login;
}



#####################################################
# a 'private' function that validates a password
####################################################
# IN: 
#    user:  the users login
#    password:  the password
#    realm:  currently unused
# OUT: 
#   uid on success
#   0 on failure
####################################################
sub _check_password {
    my ($self,$user,$password,$realm) = @_;
    $user = $self->{'sql'}->quote($user);
    my $sqlstmt="select uid,password from users where login = $user";
    my ($uid,$crypted_password)
	= $self->{'sql'}->selectrow_array($sqlstmt);
    if ($self->{'sql'}->err){
	$self->error->log_error(undef,"OmniTurtle::UserGroups::_check_password, $sqlstmt" .$self->{'sql'}->errstr,3,undef);
	return;
    }
    return if (!$uid);
    my $compare_password = $self->unix_md5_crypt($password,$crypted_password);
    if ($crypted_password eq $compare_password) {
	return $uid;
    } else {
	return;
    }
}


#####################################################
# change a users password
####################################################
# IN: 
#    user:  the users login
#    password:  the password
# OUT: 
#   1 on success
#   0 on failure
####################################################
sub change_password {
    my ($self,$uid,$password) = @_;
    $password = $self->{'sql'}->quote($self->unix_md5_crypt($password,$self->_make_salt));
    my $sqlstmt="update users set password = $password where uid = $uid";
    if ( ! $self->{'sql'}->do($sqlstmt)){
	$self->error->log_error('Changing Password Failed',"OmniTurtle::UserGroups::change_password, $sqlstmt" .$self->{'sql'}->errstr,3,1);
	return;
    } else {
	return 1;
    }
}


sub _decode_permissions{
    my ($self,$perms) = @_;
    my %perms_hash;
    $perms_hash{'s'} = $perms & 8 ? 1 : undef;
    $perms_hash{'a'} = $perms & 4 ? 1 : undef;
    $perms_hash{'w'} = $perms & 2 ? 1 : undef;
    $perms_hash{'r'} = $perms & 1 ? 1 : undef;
    return %perms_hash;
}

sub _add_permission{
    my ($self,$perms,$added) = @_;
    my $return_val=0;
    my %decoded_perms = $self->_decode_permissions($perms);
    if (!$decoded_perms{$added}){
	$return_val=$perms+$self->_perm_char_to_number($added);
    } else {
	$return_val=$perms;
    }
    return $return_val;
}

sub _remove_permission{
    my ($self,$perms,$removed) = @_;
    my $return_val=0;
    my %decoded_perms = $self->_decode_permissions($perms);
    if ($decoded_perms{$removed}){
	$return_val=$perms-$self->_perm_char_to_number($removed);
    } else {
	$return_val=$perms;
    }
    return $return_val;
}


####################################################
#  I use a variation on unix perms here.. I'm not
#  sure if this is the best approach,
#  and am open to suggestions.
# Actually considering that I've written this whole
# damn library around these perms, your idea better
# be a HUGE improvement to get me to consider
# a switch!
#####################################################
# 8 Grant Admin
# 4 Admin
# 2 Write
# 1 Read
####################################################
sub _perm_char_to_number{
    my ($self,$perm) = @_;
    if ($perm eq "s"){
	return 8;
    } elsif ($perm eq "a"){
	return 4;
    } elsif ($perm eq "w"){
	return 2;
    } elsif ($perm eq "r"){
	return 1;
    } else {
	return;
    }
}

sub _encode_permissions{
    my ($self,$perms) = @_;
    my $perm=0;
    if ($perms->{'s'}){ $perm+=8; }
    if ($perms->{'a'}){ $perm+=4; }
    if ($perms->{'w'}){ $perm+=2; }
    if ($perms->{'r'}){ $perm+=1; }
    return $perm;
}

##########################################################
# A set of private function that returns
# a random password 8 chars in length.
##########################################################
sub _rand_char{
  my ($self,$string) = @_;
  return substr($string, (int rand(32767)) % length($string), 1);
}

sub _rand_password {
  my $self = shift;
  my $consonants = "bcdfghjklmnprstvwxyz";
  my $vowels = "aeiou";
  return $self->_rand_char($consonants).$self->_rand_char($vowels).$self->_rand_char($vowels).
    $self->_rand_char($consonants).$self->_rand_char($vowels).$self->_rand_char($consonants).
      int rand(10).int rand(10);
}


#######################################
# A private function that returns
# a 8 char salt value for use in  MD5
# based password & cookie functions
# NOTE: This does not call srand
# becouse I don't want to accidently
# call it twice (bad idea), 
# perl versions >  5.004 will do it
# automagically for you on the first use
# of the rand function.  Thus the die!
#######################################
sub _make_salt { 
  die "need perl version > 5.004"  if ($] < 5.004);
  my ($salt,$i);
  for ($i=0;$i<8;$i++){
    $salt.=join '', ('.', '/', 0..9, 'A'..'Z', 'a'..'z')[rand 64];
  }
  return $salt;
}

1;

__END__





###############################################################
# MISC DEV NOTES GO HERE :)
###############################################################

=pod

=head1 NAME

UserGroups - User and Groups permission management module.

=head1 SYNOPSIS

  use UserGroups::Generic;
  my $ug = new UserGroups::Generic($dbh,$user_ticket);

  if ($ug->check_permission('TEST_OBJECT'),'r'){
     print "You have premission to read this!";
  } else {
     print "Access Denied!";
  }

=head1 METHODS

Initialization:  L<new|"new">

=head1 DESCRIPTION

The basic premise of module is as follows: 

Everything is an object. This could be anything from a webpage, a form on a webpage, or an entry in a database.

Users are arranged in groups. Both groups and users can have Read, Write, Admin, Grant Admin. Grant Admin permission set on objects.

B<Read>:  The user can view the object, but not modify it.

B<Write>: The user may modify the object.

B<Admin>: The user may grant others that are in users group, or in groups below it, group permissions on the object.  However the user may not allow the other users to have administrative privledges on the item.

B<Grant Admin>: The user may grant others that are in his group or in groups below his group permissions on the object, includeing administrative privledges.

=head1 METHODS

=head2 new

The first method you should call. Takes a dbi handle and a session id as arguments.  If a session id is not given, it will automatically create one.  The user ticket can be retrieved by calling 

my $ug = new UserGroups::Generic($dbh,$session_id);

How you get the session_id is left totally up to you, however I usually store it in cookies and use it like so:

my $ug = new UserGroups::Generic($dbh,$cookie);
  if (!$cookie){
      $cookie=$ug->session_id;
      $r->header_out('Set-Cookie',"ticket=$cookie");
  }

=head2 error

returns the error string of the last error that occured.

  if (!$ug->gid){
      print $ug->error;
  }

=head2 session_id

returns the session id, wich will be either the one that was passed to new, or the one that was created after not being passed a cookie.
$cookie=$ug->session_id;

=head2 login

attempt to login an user. Is passed the user login, and the password.  Returns the user id on success, and 0 on login failure.

 if ($ug->login($login,$password) {
      print "Login Successfull\n";
 } else {
      print "Login Failure\n";
 }

=head2 add_user_object

Adds permissions to an object for a single user.  Is passed the name of the object, the uid to grant permissions on the object ot, and a reference to a hash containinig the permissions to grant.  The object name is limited to 30 characters.

  my %perm = {
     's' =>  0,
     'a' =>  0,
     'w' =>  0,
     'r' =>  1
  };
  $ug->add_user_object('RED_POTATO',$uid,\%perm);

The example above will grant the user read permission on object RED_POTATO.  This could be usefull for a situation where the users group is denied all permissions on the object, but you want this user to be able to view it.

=head2 add_group_object

does the exactly the same thing as the add_user_object method, except that this works on groups.

 $ug->add_user_object('RED_POTATO',$gid,\%perm);

=head2 remove_users_permissions

Removes either a users permissions on an object.  Is passed the users_id. Returns 1 on success, 0 on failure.
  $ug->remove_users_permissions($uid);

=head2 set_user_permissions

Adds or removes a permission of type ('s','a','w','r') to an already existing user object.  Is passed the id of the permission to add or remove, the permission, and a true value to add it, or undef to remove it.

 $ug->set user_permissions(23,'r',1);

This will add read permission to object id 23, and 

 $ug->set user_permissions(23,'r',undef);

will remove it.

=head2 set_group_permissions

Again, same as above, except sets group permissions.

 $ug->set user_permissions(1,'r',undef);

removes read permissions to group object 1.

=head2 users_objects 

returns all objects that a user has explicitly set on.  This only returns objects that are directly linked to the user, not objects that the user has permissions to becouse of the group he is in.  To find the objects that are set via groups, use the L<"group_objects"> method.

If is passed a user id, will return a reference to a hash containing all the objects and thier permissions on that user, if not, will return data on the current user.

   my $objects=$ug->users_objects($uid);
   foreach (keys %$objects){
      print "Object ".$objects->{$_}{'name'}.", ID $_\n";
      print "has these permissions:\n";
      print "Grant Admin\n" if $objects->{$_}{'s'};
      print "Admin\n" if $objects->{$_}{'a'};
      print "Write\n" if $objects->{$_}{'w'};
      print "Read\n" $objects->{$_}{'r'};
   }

=head2 group_objects

same as above, except returns information on the objects a group has permissions set on.


=head2 permissions

given a object name and an optional uid will return the permissions the user has on that object.  It does this by first checking to see if the user has permissions explicitly set on the object, and if not it traverses the group tree attempting to find permissions.  It returns the permissions as a hash with the keys s, a, w, & r.  If a key has the value set the user has permission.

    my %perms = $ug->permissions('RED_POTATO',$uid);
    if ($perms{'r'}){
      print "you may read this.\n";
    } elsif ($perms{'w'}){
      print "you may modify this.\n";
    } elsif ($perms{'a'){
      print "you may allow others to also read and modify this\n";
    } elsif ($perms{'s'){
      print "you may allow others to also read and modify this and allow grant these powers to others.\n"
    } else {
      print "ACESS DENIED!";
    }


=head2 check_permission

Only checks one type of permission on an object and returns whether or not the user has it  As on other functions, if not passed a uid, will assume the current user.  This function really only calls the permissions fuction above and then only returns the permission.  So if you are going to be doing a lot of work with the different permisisons it is much more efficient to call the permissions function and get all the permission on the object.  That said this is here so you can do a quick check like so:

   print "Location: /login\n\n" if (!$Omni->check_permission("THIS_PAGE.html","r"));


=head2 uid

returns a user id of either the current user or the id corresponding to a login.  This will retreive the current users id.

my $uid = $ug->uid();

=head2 user_login

The inverse of the above.  Will return the login of either the current user, or the uid it was passed.

   print "Hello, ".$ug->uid();

=head2 users_group 
 
 returns a reference to an alpabetically sorted array containing the group a user belongs to.  



=head1 SEE ALSO

L<UserGroups::Postgresql>, L<UserGroups::Oracle>, L<UserGroups::Generic>

=head1 AUTHOR INFORMATION

Copyright 2000, Nathan Stitt.  All rights reserved.  

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself.

Address bug reports and constructive comments to: nathan@stitt.org 
or http://www.stitt.org/

send flames to /dev/null only please :)

=cut
