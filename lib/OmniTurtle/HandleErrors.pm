package OmniTurtle;

use strict;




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
    push @{$self->{'ERRORS'}} ,({
				 'public'   => $public_message,
				 'private'  => $private_message,
				 'severity' => $severity,
				 'time'     => time,
				 'shown'    => $shown,
				});
    if ($severity > 3){
#      die "$public_message\n$private_message";
    }
    warn "$public_message\n$private_message";
}

##
# The counterpart of the log_error method.
# this loops through the errors, prints the ones that are
# marked ok to show in a nice table, and then logs them
# all to the database in the errors table.
##
sub flush_errors {
    my $self = shift;
    my @errors = ();
    foreach my $error (@{$self->{'ERRORS'}}){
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
