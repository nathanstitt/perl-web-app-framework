package OmniTurtle::ErrorHandler;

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
my $VERSION = '0.4';

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    return $self;
}


###
# The all singing, danceing, and drinking
# erorr method!
# takes two messages: one for 'public' consumption
# wich will be show to the user if it's deemed nessacery
# based on the severity, and one that will be logged, emailed
# paged whatever.
# the severity is:
#    1  negligable
#    2  might be serious
#    3  serious, but not fatal
#    4  (or above) stop right now dammit!
#
# show_error:
# if true the private message will be shown to the users screen.



sub log_error {
    my ($self,$public_message,$private_message,$severity,$shown) = @_;
    my $Omni = OmniTurtle->instance();
    push @{$Omni->{'ERRORS'}} ,({
				 'public'   => $public_message,
				 'private'  => $private_message,
				 'severity' => $severity,
				 'time'     => time,
				 'shown'    => $shown,
				});
    if ($severity > 3){
#      die "$public_message\n$private_message";
    }
    use Carp qw(cluck);
    cluck "$public_message\n$private_message";
}

##
# The counterpart of the log_error method.
# this loops through the errors, prints the ones that are
# marked ok to show in a nice table, and then logs them
# all to the database in the errors table.
##
sub flush_errors {
    my $self = shift;
    my $Omni = OmniTurtle->instance();
    my @errors = ();
    foreach my $error (@{$Omni->{'ERRORS'}}){
	push (@errors, $error->{'public'}) if ($error->{'shown'});
    }
    if (@errors){
	print "<hr>\n";
	print "<center>\n";
	print "<table bgcolor=yellow><tr><th align=center>The following errors were encountered while processing this page:</th></tr>\n";
	foreach my $error (@errors){
	    print "<tr><td>$error</td></tr>\n";
	}
	print "</table></center>\n";
    }
}

#	foreach my $error (@{$self->{'ERRORS'}}){

1;
