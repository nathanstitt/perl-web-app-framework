package OmniTurtle;

##########################################################################################
# Copyright 2001, Nathan Stitt.  All rights reserved.
#
# This module is free software; you can redistribute it and/or modify it
# under the terms of either:
# a) the GNU General Public License as published by the Free Software
#   Foundation; either version 2, or (at your option) any later version,
# or
# b) the "Artistic License" which comes with this module.
#
# The most recent version and docs are available at:
# http://www.stitt.org/
##########################################################################################

use strict;
use base qw(Class::Singleton);


my $DEBUG = 0;

# 
# Simply creates a new blessed object in package OmniTurtle.
# This is not called "new" because $Omni is a Class::Singleton
# See perldoc Class::Singleton for more about that.
#
sub _new_instance {
  my $pkg = shift;
  my $class = ref( $pkg ) || $pkg;
  my $self = bless( {}, $class );
  return $self;
}

##
# If i had to pick the most important method of the bunch
# this would be it.  This goes out an populates the
# $Omni struct.  Of course we all know that perl doesn't 
# have structs, but this will be our little secret, ok?
#
# This calls the subroutines below
# to populate various bits of the object. Order is
# important, since some init methods rely on others
# already being there.
##
sub fire_it_up {
    my $self = shift;

    $self->{'error'}=new OmniTurtle::ErrorHandler;

    # add the mod_perl request object to our 'struct'
    $self->{'apache'}=Apache->request();

    # add our hacked up CGI::Minimal object
    $self->{'cgi'} = new CGI::Minimal;

    # add our all important database connection!
    $self->{'sql'} = DBI->connect("DBI:Pg:dbname=omniturtle", "nas", "") || die "can't connect!";

    $self->{'template'} = new OmniTurtle::Template;

    # get our cookies
    $self->get_cookies();

    # set the session objects.  We actually use two sessions.  One for internal use for small varibles
    # that are changed frequently and are shared between the apache children.
    # The other is the user session.
    $self->_set_sessions();

    # set up our permissions object.
    $self->{'perms'} = new OmniTurtle::UserGroups::Postgresql;

    $self->{'template'} = new OmniTurtle::Template;



}

# a bunch of generic functions so we can do things like:
# $Omni->cgi->param() rather than $Omni->{'cgi'}->param().  I think
# it just looks a lot neater this way, and it helps
# to enforce our use strict param.   Of course this
# comes with a cost, as it adds a few milliseconds on
# to our request.  I don't use them internally for that
# reason, but I encourage you to do so in your code.

sub apache	{ return $_[0]->{'apache'};   }
sub template    { return $_[0]->{'template'}; }
sub cgi 	{ return $_[0]->{'cgi'};      }
sub sql 	{ return $_[0]->{'sql'};      }
sub perms	{ return $_[0]->{'perms'};    }
sub error       { return $_[0]->{'error'};    }
sub user 	{ return $_[0]->{'user'};     }


# Order is just as important here as it is in the fire_it_up method above.
# Modules depend on the the sql connection and the two session hashes.

# If we do not undef them before the sessions and the sql, then you get weird coredumps
# and you will do the following:

# Coredump at 9:30 pm.  Twiddle code around untill midnight, adding print statements,
# untill you narrow the problem down to attempting to write the hash to database.
# Download newest Apache::Session, postgres, and DBI code.  Still coredump.  Pore through
# Apache::Session code untill 2:30 am.  Start up debugger and step through code.  Eyes are
# so bleary that you still miss the obious fact that Apache::Session is trying to
# use a sql connection that no longer exists.

# Sentence the Apache::Session author to eternal damnation and resolve
# to write a better module yourself. Stagger to bed at 4:30 am.

# Wake up next morning, immediatly spot the problem and go back to bed.  Write long diatribes such as
# this one into source code for no appearent reason other than to increase the line count.

# DONT LET THIS HAPPEN TO YOU!

sub cleanup_your_mess {
    my $self = shift;

    undef $self->{'perms'};

    untie %{$self->{'site'}};

    untie %{$self->{'user'}};

    $self->{'sql'}->disconnect;

    undef $self->{'sql'};

    $self = {};
    undef $self;
    warn "cleaned up!";

}

sub DESTROY {
  my $self = shift;
  warn scalar(localtime)." <<Another ", ref( $self ), " bites the dust>>\n"	if $DEBUG;
}






sub _set_sessions {
  my $self = shift;

  # first set up our internal session.  This is used for storage of varibles that need to be
  # shared between the apache children.
  undef my (%internal_session);
  unless (
	  eval {tie %internal_session, 'Apache::Session::Postgres', '6b9cad60a3ebc3d75b5b1b2cf2083807',
		    { Handle => $self->{'sql'}, Commit => 0 };
	    }) {
      die "  (OmniTurtle::set_session) Invalid internal cookie.  $@.\nThis is BAD,BAD,BAD!" if $DEBUG;
  }

  # make Session a member of $self
  $self->{site} = \%internal_session;

 # warn scalar(localtime)."  (OmniTurtle::set_session) Got cookie, session is ".$self->{'cookies'}->{bbcookie} if $DEBUG;

  # 6b9cad60a3ebc3d75b5b1b2cf2083807  is the key for our internal session where the program
  # shares data between the apache processes.
  # don't want some 'clever' guy passing us a cookie named that now do we?
  if ($self->{'cookies'}->{bbcookie} ne "6b9cad60a3ebc3d75b5b1b2cf2083807"){
    $self->{SESSION_KEY} = $self->{'cookies'}->{bbcookie} || undef;
  }
  $self->{GOT_COOKIE} = 1 if ($self->{SESSION_KEY});

  undef my (%user_session);
  unless (
	  eval {
	      tie %user_session, 'Apache::Session::Postgres', $self->{SESSION_KEY},
		  { Handle => $self->{'sql'}, Commit => 0 };
	  }) {
      warn "  (OmniTurtle::set_session) Invalid session cookie: $@"	if $DEBUG; 
      tie %user_session, 'Apache::Session::Postgres', undef,
	  { Handle => $self->{'sql'}, Commit => 0 };
      $self->{SESSION_KEY}=$self->{user}->{'_session_id'};
  }
  
  # make Session a member of $self
  $self->{'user'} = \%user_session;
  warn scalar(localtime)."  (OmniTurtle::set_session) SESSION KEY is ".$self->{user}->{'_session_id'} if $DEBUG;
  return $self;
}

1;

__END__


create table Errors
(
 error_id SERIAL,
 message VARCHAR(100),
 email_flag char(1) default 't' check (email_flag in ('t','f')),
 severity integer,
 module char(25),
 line integer,
 occured integer
)
