package OmniTurtle::UserGroups::Generic;

# See the bottom of this file for the POD documentation.  Search for the
# string '=head'.

# You can run this file through either pod2man or pod2html to produce pretty
# documentation in manual or html file format (these utilities are part of the
# Perl 5 distribution).

# Copyright 1995-1999, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# but I do request that this copyright  notice remain attached to the file.
# You may modify this module as you wish, but if you redistribute a
# modified version, please attach a note listing the modifications you have made.

# This is a generic database access class for the UserGroups module.  It implements all the 
# sql specific methods in a (hopefully) database neutral manner.



@ISA = qw( Crypt::PasswdMD5 OmniTurtle::UserGroups);

use OmniTurtle::UserGroups;

use Apache::Session::Postgres;
use vars qw($sql %session);
use strict;
my $VERSION = '0.5';


sub new {
    my $self = shift;
    *sql=shift;
    my $session_id = shift;
    if ($session_id){
	tie %session, 'Apache::Session::Postgres', 
	        $session_id, { Handle => $sql, Commit => 0 };
    } else {
	tie %session, 'Apache::Session::Postgres', undef, { Handle => $sql, Commit => 0 };
    }
    bless { error => '' }, $self;
}


sub DESTROY {
    my $self = shift;
    $session{'time'}=time;
    untie %session;
}

#####################################################
# sets or returns the error message of the last error.
####################################################
# IN:  
#     erorr message
# OUT: 
#    error message
####################################################
sub error {
    my ($self,$message) = @_;
    if ($message){
	$self->{'error'}=$message;
	warn $message;
    } else {
	return $self->{'error'}=$message;
    }
}

#####################################################
# Returns the session id. 
####################################################
# IN:  
#     null
# OUT: 
#    The sessions id (a twenty somthing char string)
####################################################
sub session_id {
    return  $session{'_session_id'};
}

#####################################################
# given an object & user id returns the permissions
# the user has on that object.
####################################################
# IN: 
#    object_id:  the name of the object 
#    user_id:   the user id to enquire on
# OUT: 
#    a hash containing:
#          s, a, w, & r
#    0 on failure.
####################################################
sub permissions {
    my ($self,$object,$user_id) = @_;
    my $permissions = 0;
     $user_id = $session{'user_id'} if (!$user_id);
    $user_id = $sql->quote($user_id);
    $object = $sql->quote($object);
    $permissions = $sql->selectrow_array("select permissions from user_permissions where object_id = $object and user_id = $user_id");
    if (!$permissions){
	$permissions = $sql->selectrow_array("
	    select permissions from group_permissions where object_id=$object and group_id in (
		 select
		      t1.id 
		   from
		       groups t1, groups t2
		   where
		       t2.l between t1.l and t1.r 
		     and
		       t2.l >= (
			    select l from groups where id = (
				select 
				     group_id
				from
				     user_to_group_mappings
				where 
				     user_id=$user_id
			    )
		       ) 
	       ) order by group_id desc limit 1
	   ");
	}
        if ($sql->err){
	    $self->error('Failed to delete object permissions on $id'.$sql->errstr);
	    return 0;
	} else {
	    return $self->_decode_permissions($permissions);
	}
}


#####################################################
# check for a permission on an object.
####################################################
# IN: 
#    object_id:  the name of the object 
#    type:      the permission to check s,a,w or r
#    user_id:   the user id to enquire on
# OUT: 
#    a hash containing:
#    1 = has permission
#    0 = lacks permission
####################################################
sub check_permission {
    my ($self,$object,$type,$user_id) = @_;
    $user_id = $session{'user_id'} if (!$user_id);
    my %perm_hash = $self->permissions($object,$user_id);
    return $perm_hash{$type};
}

#####################################################
# attempt to login a user
####################################################
# IN: 
#    user:  the users login
#    password:  the password
#    realm:  currently unused
# OUT: 
#   1 on success
#   0 on failure
####################################################
sub login {
    my ($self,$user,$password,$realm) = @_;
    my $user_id = $self->_check_password($user,$password,$realm);
    if ($user_id){
       	$session{'user_login'}=$user;
	$session{'user_id'}=$user_id;
	$session{'logon_time'}=time;
	return 1;
    } else {
	return 0;
    }
}

#####################################################
# adds permissions to an object for a user
####################################################
# IN:  
#    object:   the name of the object
#    user_id:  the user id to set permissions for
#    perms:    a reference to a hash containing what
#              permissions to set
# OUT: 
#    1 on success 
#    0 on failure.
####################################################
sub add_user_object {
    my ($self,$object,$user_id,$perms)=@_;
    my $perm=$self->_encode_permissions($perms);
    $object=$sql->quote($object);
    $user_id=$session{'user_id'} if (!$user_id);
    $sql->do("INSERT INTO user_permissions (object_id,user_id,permissions) VALUES ($object,$user_id,$perm)");
    if ($sql->err){
	$self->error('Failed to delete object permissions on $id'.$sql->errstr);
	return 0;
    } else {
	return 1;
    }
}

#####################################################
# adds permissions to an object for a group
####################################################
# IN:  
#    object:   the name of the object
#    group_id: the group id to set permissions for
#    perms:    a reference to a hash containing what
#              permissions to set
# OUT: 
#    1 on success 
#    0 on failure.
####################################################
sub add_group_object {
    my ($self,$object,$group_id,$perms)=@_;
    my $perm=$self->_encode_permissions($perms);
    $object=$sql->quote($object);
    $sql->do("INSERT INTO group_permissions (object_id,group_id,permissions) VALUES ($object,$group_id,$perm)");
    if ($sql->err){
	$self->error('Failed to delete object permissions on $id'.$sql->errstr);
	return 0;
    } else {
	return 1;
    }
}

#####################################################
# Remove objects from the datbase.
#####################################################
# IN:
#    id:  the id of the object 
# OUT:
#    1 on success 
#    0 on failure.
####################################################
sub remove_users_permissions{
  my ($self,$object,$user_id) = @_;
  $user_id=$sql->quote($user_id);
  $sql->do("delete from user_permissions where id = $user_id");
  if ($sql->err){
    $self->error('Failed to delete object permissions on $id'.$sql->errstr);
    return 0;
  } else {
    return 1;
  }
}

sub remove_group_permissions{
  my ($self,$group_id) = @_;
  $group_id=$sql->quote($group_id);
  $sql->do("delete from group_permissions where id = $group_id");
  if ($sql->err){
    $self->error('Failed to delete object permissions on $id'.$sql->errstr);
    return 0;
  } else {
    return 1;
  }
}

#####################################################
# Set permissions on an object.
#####################################################
# IN:
#    type:  the type of object either 'u' for 
#           user object, or 'g' for group object
#    id:    the id of the object 
#    perm:  the permission to add or remove from
#           the object
#    op:    1 to add the permission
#           0 to remove the permission
# OUT:
#    1 on success 
#    0 on failure.
####################################################
sub set_user_permissions{
   my ($self,$id,$perm,$op) = @_;
   $id=$sql->quote($id);
   my $new_perm=undef;
   eval {
     $sql->{AutoCommit} = 0; # start a transaction;
     my $perms=$sql->selectrow_array("select permissions from user_permissions where id = $id");
     if ($op){
       $new_perm=$self->_add_permission($perms,$perm);
     } else {
       $new_perm=$self->_remove_permission($perms,$perm);
     }
     $sql->do("update user_permissions set permissions = $new_perm where id = $id");
   };
   if( $@ ) {
     $self->error("Database error:".$sql->errstr."Transaction has been rolled back...");
     $sql->rollback(); #just die if rollback is failing
     $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
     return 0;
   } else {
     $sql->commit; # commit the transaction
     $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
   }
}

sub set_group_permissions{
   my ($self,$id,$perm,$op) = @_;
   $id=$sql->quote($id);
   my $new_perm=undef;
   eval {
     $sql->{AutoCommit} = 0; # start a transaction;
     my $perms=$sql->selectrow_array("select permissions from group_permissions where id = $id");
     if ($op){
       $new_perm=$self->_add_permission($perms,$perm);
     } else {
       $new_perm=$self->_remove_permission($perms,$perm);
     }
     $sql->do("update group_permissions set permissions = $new_perm where id = $id");
   };
   if( $@ ) {
     $self->error("Database error:".$sql->errstr."Transaction has been rolled back...",1,1);
     $sql->rollback(); #just die if rollback is failing
     $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
     return 0;
   } else {
     $sql->commit; # commit the transaction
     $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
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
#    user_id:   the user id to enquire on
# OUT: 
#    a hash refernece containing:
#         id of perm, name of perm, s, a, w, & r
#    0 on failure.
####################################################
sub users_objects{
    my ($self,$user_id) = @_;
    $user_id = $session{'user_id'} if (!$user_id);
    $user_id = $sql->quote($user_id);
    my $sth = $sql->prepare("select id,object_id,permissions from user_permissions where user_id = $user_id");
    $sth->execute() || $self->Error($sql->errstr,1,1);
    my %perms;
    while (my @row = $sth->fetchrow_array) {
	$perms{$row[0]}={'name'=>$row[1],$self->_decode_permissions($row[2])};
    }
    $sth->finish();
    if ($sql->err){
	$self->error('Failed to delete object permissions on $id'.$sql->errstr);
	return 0;
    } else {
	 return \%perms;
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
#    group_id:   the group id to enquire on
# OUT: 
#    a hash refernece containing:
#         id of perm, name of perm, s, a, w, & r
#    0 on failure.
####################################################
sub group_objects{
    my ($self,$group_id) = @_;
    $group_id = $sql->quote($group_id);
    my $sth = $sql->prepare("select id,object_id,permissions from group_permissions where group_id = $group_id");
    $sth->execute() || $self->Error($sql->errstr,1,1);
    my %perms;
    while (my @row = $sth->fetchrow_array) {
	$perms{$row[0]}={'name'=>$row[1],$self->_decode_permissions($row[2])};
    }
    $sth->finish();
    if ($sql->err){
	$self->error('Failed to delete object permissions on $id'.$sql->errstr);
	return 0;
    } else {
	 return \%perms;
    }
}




#####################################################
# returns a user id of either the current user or
# the id corresponding to a login.
####################################################
# IN: 
#    OPTIONAL user_login: the user login to lookup
# OUT: 
#    user_id: either the user_id of the user login
#             or the user_id of the current user.
#    0 on failure
####################################################
sub user_id{
    my ($self,$user_login) = @_;
    my $user_id=undef;
    if (!$user_login){
	$user_id = $session{'user_id'};
    } else {
	$user_login=$sql->quote($user_login);
	$user_id = $sql->selectrow_array("select id from users where login=$user_login")
    }
    if (!$user_id){
	$self->error("Failed to find user_id for user: $user_login".$sql->errstr);
	return 0;
    } else {
	return $user_id;
    }    
}

#####################################################
# returns a user login of either the current user or
# the login corresponding to an id.
####################################################
# IN: 
#    OPTIONAL user_id: the user id to lookup
# OUT: 
#    user_login: either the user_login of the user id
#             or the user_login of the current user.
#    0 on failure
####################################################
sub user_login {
    my ($self,$user_id) = @_;
    $user_id = 0 if (!$user_id);
    my $user_login = undef;
    if (!$user_id){
	$user_login = $sql->selectrow_array("select login from users where id=$user_id")
	    || $self->error($sql->errstr,1,1);
    } else {
	$user_login = $session{'user_login'};
    }
     if (!$user_login){
	#$self->error("Failed to find user_login for user: $user_login".$sql->errstr);
	return 0;
    } else {
	return $user_login;
    }
}

#####################################################
# returns a reference to an alpabetically sorted array
# containing the groups a user belongs to
####################################################
# IN: 
#    OPTIONAL user_id: the user id to lookup
# OUT: 
#    reference to an array containing the id and 
#    name of each group.
####################################################
sub users_group {
    my ($self,$user_id) = @_;
    $user_id = $session{'user_id'} if (!$user_id);
    $user_id=$sql->quote($user_id);
    my $sth = $sql->prepare
      ("select id,name from groups where id in (select group_id from user_to_group_mappings where user_id = $user_id)");
    $sth->execute;
    my $groups = $sth->fetchall_arrayref;
    if ($sql->err){
	$self->error("Failed to retrieve groups that user $user_id is in".$sql->errstr);
	return 0;
    } else {
	return $groups;
    }
}

#####################################################
# store or retrive values from the user session
# the user session should not be used for long term
# storage!  It is a cache only!
# if called like: $obj->memory('key','value') will
# set the value of key to value, if called like:
# $obj->memory('key') will return the value  key
####################################################
# IN: 
#    key:  the name of the object
#    OPTIONAL value:  if set the value will be stored
# OUT: 
#   the value of the key that was passed.
####################################################
sub memory {
    my ($self,$key,$value) = @_;
    if ($key){
	$value ? $session{$key} = $value            # modify attribute
	    : return $session{$key};                # retrieve attribute
   } 
    return $session{$key};
}

#####################################################
# a 'private' function that validates a password
####################################################
# IN: 
#    user:  the users login
#    password:  the password
#    realm:  currently unused
# OUT: 
#   user_id on success
#   0 on failure
####################################################
sub _check_password {
    my ($self,$user,$password,$realm) = @_;
    $user = $sql->quote($user);
    my ($user_id,$crypted_password)
	= $sql->selectrow_array("select id,password from users where login = $user");
    return 0 if (!$user_id);
    my $compare_password = $self->unix_md5_crypt($password,$crypted_password);
    if ($crypted_password eq $compare_password) {
	return $user_id;
    } else {
	return 0;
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
  my ($self,$user_id,$password) = @_;
  $password = $sql->quote($self->unix_md5_crypt($password,$self->_make_salt));
  return $sql->do("update users set  password = $password where id = $user_id");
}

#####################################################
# returns a reference to an alpabetically sorted array
# containing the users in a group.
####################################################
# IN:
#    OPTIONAL user_id: the user id to lookup
# OUT: 
#    user_login: either the user_login of the user id
#             or the user_login of the current user.
#    0 on failure
####################################################
sub users_in_group {
  my ($self,$group_id) = @_;
  $group_id=1 if (!$group_id);
  $group_id=$sql->quote($group_id);
  my $sth = $sql->prepare ("select id,login from users where id in(
                                  select user_id from user_to_group_mappings where group_id = $group_id
                            ) order by login");
  $sth -> execute;
  if ($sql->err){
      $self->error('Failed to retrieve users in group $group_id'.$sql->errstr);
      return 0;
  } else {
      return $sth->fetchall_arrayref;
  }

}

#####################################################
# returns a reference to an array
# containing groups above the group up to & inc.
# the group to user belongs to.
####################################################
# IN: 
#    group_id: the group to start at.
# OUT: 
#    reference to an array containing the id & name
#    of each group
####################################################
sub parent_groups {
    my ($self,$group_id) = @_;
    $group_id=1 if (!$group_id); #  if not passed an id, assume they want to take it from the top
    $group_id=$sql->quote($group_id);
    my $sth = $sql->prepare("
           SELECT
              t1.id,t1.name 
           FROM
               groups t1, groups t2
           WHERE
               t2.l between t1.l and t1.r 
             AND
               t2.id = $group_id
             AND 
               t1.l >= (
                    select l from groups where id = (
                        select 
                             group_id
                        from
                             user_to_group_mappings
                        where 
                             user_id=$session{'user_id'}
                    )
               ) 
           order by t1.l");
    $sth -> execute;
    if ($sql->err){
	$self->error('Failed to retrieve users in group $group_id'.$sql->errstr);
	return 0;
    } else {
	return $sth->fetchall_arrayref;
    }
}

#####################################################
# returns a reference to an array
# containing groups below the group
####################################################
# IN: 
#    group_id: the group to start at.
# OUT: 
#    reference to an array containing the id & name
#    of each group
####################################################
sub children_groups {
    my ($self,$group_id) = @_;
    $group_id=1 if (!$group_id);
    $group_id=$sql->quote($group_id);
    my $sth = $sql->prepare("select id,name from Groups where parent = $group_id and id != $group_id");
    $sth->execute();
   if ($sql->err){
	$self->error('Failed to retrieve users in group $group_id'.$sql->errstr);
	return 0;
    } else {
	return $sth->fetchall_arrayref;
    }
}
####################################################
#  returns all groups below the current group
#####################################################
# IN: 
#    group_id:  the group_id to start from
# OUT:
#   a database handle, should be a hash ref. FIXME
####################################################
sub all_children_groups {
    my ($self,$group_id) = @_;
    $group_id=1 if (!$group_id);
    $group_id=$sql->quote($group_id);
    my $sth = $sql->prepare("
    SELECT t1.id,t1.name FROM Groups t1, Groups t2 
    WHERE t2.l<t1.r AND t2.r>t1.r AND
          t2.id = $group_id
    ORDER BY t1.l
    ");
    $sth->execute();
    if ($sql->err){
	$self->error('Failed to retrieve users in group $group_id'.$sql->errstr);
	return 0;
    } else {
	return $sth->fetchall_arrayref;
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
    my ($self,$group_name,$group_parent,$perms) = @_;
    return 0 if (!$group_name);
    my $perm=$self->_encode_permissions($perms);
    $group_parent = 1 if (!$group_parent);
    $group_parent = $sql->quote($group_parent);
    my $r_value=$sql->selectrow_array("select r from Groups where id=$group_parent");
    if ($r_value){
	my $row_id=0;
	$group_name=$sql->quote($group_name);
	eval {
	    $sql->{AutoCommit} = 0; # start a transaction;
	    $sql->do("UPDATE groups SET r=r+2 WHERE r>=$r_value");
	    $sql->do("UPDATE groups SET l=l+2 WHERE l>=$r_value");
	    $sql->do("INSERT INTO groups (parent, l, r, name) VALUES ($group_parent,$r_value,$r_value+1,$group_name)");
	    my $group_id = $sql->selectrow_array("select currval('groups_seq')");
	    if ($perm){
		$sql->do("INSERT INTO group_permissions (object_id,group_id,permissions) VALUES ('GROUP_$group_id',$group_id,$perm)");
	    }
	    $sql->do("INSERT INTO user_permissions (object_id,user_id,permissions) VALUES ('GROUP_$group_id','$session{'user_id'}','15')");
	};
	if( $@ ) {
	    $self->Error("Database error:".$sql->errstr."Transaction has been rolled back...",1,1);
	    $sql->rollback(); #just die if rollback is failing
	    $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
	    return 0;
	} else {
	    $sql->commit; # commit the transaction
	    $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
	    return $row_id;
	}
    } else {  
	return 0;
    }
}

####################################################
#  Create a user.
#####################################################
# IN:
#   group_id:  tne group to plop them in
#   login:  the login to give them
#   perms:   a hash ref, what permissions to give them
# OUT:
#   1 on sucess
#   0 on failure
####################################################
sub new_user {
  my ($self,$group_id,$login,$perms) = @_;
  my $perm=$self->_encode_permissions($perms);
  my $object="GROUP_$group_id";
  $object=$sql->quote($object);
  $group_id=$sql->quote($group_id);
  $login=$sql->quote($login);
  my $password = $self->_rand_password();
  my $crypted_password = $sql->quote($self->unix_md5_crypt($password,$self->_make_salt()));
  eval {
    $sql->{AutoCommit} = 0; # start a transaction;
    $sql->do("insert into users (login,password) values ($login,$crypted_password)");
    $sql->do("insert into user_to_group_mappings (
                 user_id,group_id
           ) values (
                 (select currval('users_seq')),$group_id
           )");
    if ($perm){
	$sql->do("INSERT INTO user_permissions (object_id,user_id,permissions) VALUES ($object,(select currval('users_seq')),$perm)");
    }
  };
  if( $@ ) {
    $sql->rollback(); #just die if rollback is failing
    $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
    return 0;
  } else {
    $sql->commit; # commit the transaction
    $sql->{AutoCommit} = 1; # turn AutoCommit back on. Do we need to do this explicitly?
    return $password;
  }
}

1;

__END__

=head1 NAME

UserGroups::Generic - Generic Database interface to the UserGroups module.

=head1 SYNOPSIS

 use UserGroups::Generic;
 my $User = new UserGroups::Generic($sql,$user_ticket);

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
