package OmniTurtle;

##########################################################################################
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################

use strict;

my $DEBUG = 1;

# puts all cookies into
# $self->{'cookies'}
sub get_cookies {
  my $self = shift;
  my $cookie = $self->{'apache'}->header_in('Cookie');
  my @cookies = split /;\s*/, $cookie;
  my $cookie_jar = {};
  foreach my $cookie_crumb (@cookies) {
    my ($name, $val) = split /=/, $cookie_crumb;
    $self->{cookies}->{$name} = $val;
  }
  return $self;
}



# Function _handle_cookies
# Sets cookies to the browser.
# Gets domain, path, session from Scoop object
# Calculates time.
sub set_cookie {
    my $self = shift;
    my $op = shift;


    # Expirey time = user pref or global, or default of 1 30-day month
    my $adj = 2592000;

    my $expire = $adj + time(); # offset the time

    # Now we plonk our formatted string into a var for use.. 
    my $expire_formatted = &Time::CTime::strftime('%a, %d %b %Y %X GMT', localtime($expire));
	
    # Get cookie domain and path from config and vars, respectively
    my $cookie_domain =  $ENV{'HTTP_HOST'};# "charlie-brown.stitt.org"; #$S->CONFIG()->{cookie_host};
    my $cookie_path = "/";# $S->{UI}->{VARS}->{rootdir} || '/';
	
    # If the user wants to logout, set a blank cookie
    # and reset all the user data
    if ($op eq 'logout') {
	warn "  (OmniTurtle::CookieUtils) Logout requested. Resetting user and cookies.\n" 	if ($DEBUG);
	$self->apache->header_out('Set-Cookie' => "bbcookie=;expires=$expire_formatted;path=$cookie_path;domain=$cookie_domain");
    }


    my $cookie=$self->user->{'_session_id'};
    # If the cookie we have doesn't match their session id, send a new one. Whee!!
    if ($self->{cookies}->{'bbcookie'} ne $cookie) {
	warn "  (OmniTurtle::CookieUtils) Setting fresh cookie session=$cookie;expires=$expire_formatted;path=/;domain=$cookie_domain\n" if ($DEBUG);
	my $c = new CGI::Cookie(-name    =>  'bbcookie',
				-value   =>  $cookie,
				-path    =>  '/',
				-expires =>  '+3M');
	$self->apache->header_out('Set-Cookie',$c);
    }

    # That's it.
    return;
}


1;
