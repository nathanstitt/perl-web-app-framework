package OmniTurtle::ModPerlHandler;

##########################################################################################
# Copyright 2001, Nathan Stitt.  All rights reserved.
#
# It may be used and modified freely, but I do request that this copyright
# notice remain attached to the file.  You may modify this module as you 
# wish, but if you redistribute a modified version, please attach a note
# listing the modifications you have made.
#
# The most recent version and docs are available at:
# http://www.stitt.org/
##########################################################################################

my $DEBUG = 1;
my $DB_DEBUG = 0;
my $PARANOID = 1;

sub handler {

    my $Omni = OmniTurtle->instance();
    $Omni->fire_it_up();

# Manually log in 'god' for debugging  use
$Omni->{'user'}->{'uid'}=1;

    warn "---------------------------------------------------------------------------------\n";
    $Omni->set_cookie();
 #   $Omni->log_error('test public msg','test private msg',2,1);

    # this could be a buffer overflow, so I've just changed it into a denial of
    # service.. heehee.
    die "What the hell? Request is:\n$ENV{'REQUEST_URI'}" if (length $ENV{'REQUEST_URI'} > 200);
    my $match;
    $Omni->{'request'} = $ENV{'REQUEST_URI'};
    $Omni->{'request'} =~s/\?.*//;
    foreach my $module (keys %{$Omni->{'sub_handlers'}}){
	if ($Omni->{'request'} =~m/^$Omni->{'sub_handlers'}->{$module}/){
	    $Omni->{'request'} =~s|^/.*?/||;
	    if ($Omni->{'request'}){
		foreach my $page (keys %{$Omni->{$module}->{'pages'}}){
		    if ($Omni->{'request'} =~s/^$page([?\/]|$)/\//){
			$Omni->{$module}->{'pages'}->{$page}->handler();
			$match=1;
			last;
		    }
		}
	    } else {
		$Omni->{$module}->handler();
	    }
		if (!$match){
		    if ($Omni->{$module}->{'pages'}->{'index'}){
			$Omni->{$module}->{'pages'}->{'index'}->handler();
		    }
		}
	    last;
	}
    }

    # set our cookie
    $Omni->set_cookie();

    # send our header
    $Omni->{'apache'}->content_type('text/html');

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
 #   print "<hr>\n";
  #  print $Omni->{'cgi'}->calling_parms_table;
    $Omni->cleanup_your_mess();
    undef $OmniTurtle::_instance;
    return 'OK';
}



1;
