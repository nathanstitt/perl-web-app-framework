package OmniTurtle::ModPerlHandler;

#use strict;
use OmniTurtle;
my $DEBUG = 1;
my $DB_DEBUG = 0;
my $PARANOID = 1;

sub handler {
    warn scalar(localtime)." <<ApacheHandler>> I've got this one...\n" if $DEBUG;
    my $Omni = OmniTurtle->instance();
    $Omni->fire_it_up();

# Manually log in 'god' for debugging  use
$Omni->{'user'}->{'uid'}=1;

    warn "fired up the machine";
    $Omni->set_cookie();
 #   $Omni->log_error('test public msg','test private msg',2,1);

    # this could be a buffer overflow, so I've just changed it into a denial of
    # service.. heehee.
    die "What the hell? Request is:\n$ENV{'REQUEST_URI'}" if (length $ENV{'REQUEST_URI'} > 200);

    $Omni->{'request'} = $ENV{'REQUEST_URI'};
    foreach my $module (keys %{$Omni->{'sub_handlers'}}){
	if ($Omni->{'request'} =~m/^$Omni->{'sub_handlers'}->{$module}->{'url'}/){
	    $Omni->{'request'} =~s|^/.*?/||;
	    if ($Omni->{'request'}){
		foreach my $page (keys %{$Omni->{$module}->{'pages'}}){
		    if ($Omni->{'request'} =~s/^$page([?\/]|$)/\//){
			$Omni->{$module}->{'pages'}->{$page}->handler();
		    }
		}
	    } else {
		$Omni->{$module}->handler();
	    }
	}
    }

    # set our cookie
    $Omni->set_cookie();

    # send our header
    $Omni->cgi->set_header();

    if (defined $Omni->{'template'}){
	print $Omni->template->output();
    } else {
	print "Content-Type: text/html\n\n";
	print "<h2>$ENV{'REQUEST_URI'} Not found!</h2>";
    }

    print "<hr>Internal Debug!<hr>\n";
    $Omni->flush_errors();
    use Data::Dumper;
    print "<pre>\n";
    print $Omni->cgi->htmlize(Dumper \$Omni);
    print "</pre>";
    print "<hr>\n";
    print $Omni->{'cgi'}->calling_parms_table;
    $Omni->cleanup_your_mess();
    undef $OmniTurtle::_instance;
    return 'OK';
}



1;
