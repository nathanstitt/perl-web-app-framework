#!/usr/bin/perl -w

##########################################################################################
# A ripper program for the Project Guttenburg Etexts.
#
# Takes the etext and with the help of a spec file converts it to docbook xml, and then
# to .tex, .dvi, .ps, and .pdf.
#
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################
use strict;
use File::Temp qw/ tempfile tempdir /;
use Config::General;
use Term::ReadKey;
use Getopt::Std;
use Data::Dumper;

our($opt_d,$opt_b,$opt_c);

getopt('dbc');
# the location to the main config file, it will tell
# us where to look for the document spec files.
# using Config::General is really overkill here,
# but I love the apache like config format it provides.
my $format_files = '/home/nathan/guttenburg/format/';

# slurp in the main config file.
my $conf = new Config::General('/home/nathan/guttenburg/formating/guttenburg.conf');
if (!$conf){
    die "unable to open main config file: /home/nathan/guttenburg/formating/guttenburg.conf";
}
# load it into %mainconf
my %mainconf = $conf->getall;

use vars qw(%b);

use lib "/home/nathan/guttenburg";

require "formating/$opt_c.pm";



#print Dumper \$b{'chops'}; #%b;
#die;
# the name of the actually etext file should either
# be in the book config file, or specified on the command line.
my $book;
if (!$opt_b){
    if ($b{'book'}){
	$book = $b{'book'};
    } else {
	die "was not passed a file to open!";
    }
} else {
    $book = $opt_b;
}

# get the base name of the book.
my $bookbase=$book;
$bookbase=~s/\d{1,}\..*$//;

# undef our record seperator, so we can easily match over multiple lines.
undef $/;

# now we open the book.  This is definatly a memory hog,
# but having a gig of memory in my machine makes it easy :)
# if anyone with more modest memory has probs with this let
# me know and I'll recode it to be less costly.
open (BOOK,$mainconf{books_location}.$book)
    || die "can't open book: $mainconf{books_location}$book";

# get a safe tempfile.. of course no one is stupid enough to run
# this ripper as root right?
my ($fh, $filename) = tempfile( DIR => '/tmp', SUFFIX => '.xml');

# start our doc header.
print $fh "<?xml version=\"1.0\" standalone=\"no\"?>\n";
print $fh "<!DOCTYPE book PUBLIC \"-//OASIS//DTD DocBook V4.1//EN\"\n";
print $fh "    \"$mainconf{'dtd_location'}\">\n";
print $fh "<book>\n";
print $fh "<bookinfo>\n";
print $fh "    <title>$b{'title'}</title>\n";
if ($b{'author'}{'first_name'} || $b{'author'}{'last_name'}){
    print $fh "    <author>\n";
    print $fh "        <firstname>$b{'author'}{'first_name'}</firstname>\n" 
          if ($b{'author'}{'first_name'});
    print $fh "        <surname>$b{'author'}{'last_name'}</surname>\n"
          if ($b{'author'}{'last_name'});
    print $fh "    </author>\n";
}

if ($b{'copyright'}{'year'} || $b{'copyright'}{'holder'}){
    print $fh "    <copyright>\n";
    print $fh "         <year>$b{'copyright'}{'year'}</year>\n"
          if ($b{'copyright'}{'year'});
    print $fh "         <holder>$b{'copyright'}{'holder'}</holder>\n"
          if ($b{'copyright'}{'holder'});
    print $fh "    </copyright>\n";
}
print $fh "</bookinfo>\n";

my $bo=<BOOK>; # suck it all into a scalar.. did I mention this eats memory?


foreach my $chop (@{$b{'chops'}}){
    $bo=~s/$chop//sg;
}

$bo=~s/\r//g;
my $regex;
my $num_chaps = scalar @{$b{'chapters'}};

for (my $c=0;$c < $num_chaps; $c++){
    if ($b{'chapters'}[$c+1]->{match}){
	$regex=$b{'chapters'}[$c]->{match}
	    ."(.*)".$b{'chapters'}[$c+1]->{match};
    } else {
	$regex=$b{'chapters'}[$c]->{match}
	    ."(.*)";
    }
    if ($bo=~m/$regex/s){
	my $chapter=$1;
	my $chapter_title;
	if ($b{'chapters'}[$c]->{'title'}){
	    $chapter_title=$b{'chapters'}[$c]->{'title'};
	} else {
	    $chapter_title=$b{'chapters'}[$c]->{match};
	}
	if ($chapter=~m/\w/){
	    print $fh "<chapter id=\"ch$c\">\n";
	    print $fh "<title>".&escape($chapter_title)."</title>\n";
	    if ($b{'chapters'}[$c]->{sections}){
		my $num_sects = scalar @{$b{'chapters'}[$c]->{sections}};
		for (my $s=0;$s < $num_sects; $s++){
		    my $matcher= $b{'chapters'}[$c]{'sections'}[$s];
		    my $non_quote_s="";
		    my $non_quote_e="";
		    my $matcher_plus=$b{'chapters'}[$c]{'sections'}[$s+1];
		    my $matcher_minus=$b{'chapters'}[$c]{'sections'}[$s-1];
		    if ($matcher_plus){
			$regex=$matcher."(.*)".$matcher_plus;
		    } else {
			$regex=$matcher_minus."(.*)".$matcher;
		    }
		    if ($chapter=~m/$regex/s){
			my $section_title;
			my $section=$1;
			if ($b{'chapters'}->[$c]{titles}{$s}){
			    $section_title=$b{'chapters'}->[$c]{titles}{$s};
			} else {
			    $section_title=$matcher;
			}
			print $fh "<section>\n";
			print $fh "<title>".&escape($section_title)."</title>\n";
			while ($section=~/$b{'paragraph_match'}/sg) {
			    my $para=$1;
			    $para=~s/\n/ /g;
			    if ($para=~m/\w/){
				print $fh "    <para>".&escape($para)."</para>\n";
			    }
			}
			print $fh "</section>\n";
		    } else {
			print "Couldn't match section regex:\n\t$regex\n";
			$chapter=~s/^\s+|\n+//g;
			print "chap start: ".substr($chapter,0,40)."\n";
		    }
		}
		print $fh "</chapter>\n";
	    } else {
		while ($chapter=~/$b{'paragraph_match'}/sg) {
		    my $para=$1;
		    $para=~s/\n/ /g;
		    if ($para=~m/\w/){
			print $fh "    <para>".&escape($para)."</para>\n";
		    }
		}
		print $fh "</chapter>\n";
	    }
	}
    } else {
	warn "Couln't match chapter regex:\n\t$regex\n";
    }

}


print $fh "</book>";
close $fh;
close (BOOK);
if ($opt_d){
    system ("less $filename");
    exit;
}
$/="\n";
my $line_number=0;
while (1) {
    system ("xemacs +$line_number $filename 2>&1") 
	&& die "cant start xemacs, whatever shall we do?";
    my @validate=`nsgmls -sv -c /usr/local/share/sgml/xml/catalog /usr/local/share/sgml/jade-1.2.1/pubtext/xml.dcl $filename 2>&1`;
    if ($validate[1]){
	$line_number=0;
	open (FILE,$filename);
	my @file=<FILE>;
	shift @validate;
	print "-----------------------------------------------------\n";
	print "                 WE HAVE ERRORS!\n";
	print "-----------------------------------------------------\n";
	print @validate;
	print "-----------------------------------------------------\n";
	foreach (@validate){
	    my @parts=split /:/;
	    $parts[2]--;
	    if ($parts[5]){
		$line_number=$parts[2] if (!$line_number && $parts[2]);
		print "Line $parts[2]: $parts[5]$file[$parts[2]]";
	    }
	}
	print "-----------------------------------------------------\n";
	print "Press q to quit, any other key to edit document again\n";
	print "-----------------------------------------------------\n";
	ReadMode 'cbreak';
	my $key = ReadKey(0);
	ReadMode 'normal';
	exit if lc($key) eq 'q';
    } else {
	last;
    }
}


`mkdir $mainconf{'books_location'}completed/$bookbase`;
chdir "$mainconf{'books_location'}completed/$bookbase";
`cp $mainconf{books_location}$book $mainconf{'books_location'}completed/$bookbase/$book`;
`mv $filename $mainconf{'books_location'}completed/$bookbase/$bookbase.xml`;
`jade -ttex -d /usr/lib/sgml/stylesheet/dsssl/ldp.dsl /usr/local/lib/sgml/jade-1.2.1/pubtext/xml.dcl $mainconf{'books_location'}completed/$bookbase/$bookbase.xml`;
`pdfjadetex $mainconf{'books_location'}completed/$bookbase/$bookbase.tex`;
`pdfjadetex $mainconf{'books_location'}completed/$bookbase/$bookbase.tex`;
`pdfjadetex $mainconf{'books_location'}completed/$bookbase/$bookbase.tex`;



sub escape {
         my ($toencode,$newlinestoo) = (@_);
         return undef unless defined($toencode);
         $toencode =~ s{&}{&amp;}gso;
         $toencode =~ s{<}{&lt;}gso;
         $toencode =~ s{>}{&gt;}gso;
         $toencode =~ s{"}{&quot;}gso;
         return $toencode;
}



__END__

openjade -t tex -d /usr/lib/sgml/stylesheet/dsssl/docbook/nwalsh/print/docbook.dsl 14tom.xml
pdfjadetex 14tom.tex


http://ourworld.compuserve.com/homepages/hoenicka_markus/sgmlhtucomline.html

jade -ttex -d /usr/lib/sgml/stylesheet/dsssl/docbook/nwalsh/print/docbook.dsl /usr/local/lib/sgml/jade-1.2.1/pubtext/xml.dcl /home/nathan/guttenburg/getty.xml

jade -t tex  -d /usr/lib/sgml/stylesheet/dsssl/docbook/nwalsh/print/docbook.dsl /usr/local/share/sgml/jade-1.2.1/pubtext/xml.dcl /home/nathan/guttenburg/getty.xml

jade -t rtf  -d /usr/lib/sgml/stylesheet/dsssl/docbook/nwalsh/print/docbook.dsl /usr/local/share/sgml/jade-1.2.1/pubtext/xml.dcl /home/nathan/guttenburg/getty.xml

tex "&jadetex" getty.tex

dvips -ogetty.ps getty.dvi

die;


while (<BOOK>) {
    my $c_cnt=0;
    s/$b{'chop_before'}//gs if $b{'chop_before'};
    s/\r//g; # Darn DOS text formating!
#warn $b{'chapters'}[$c_cnt]{match};
warn Dumper \$b{'chapters'}[$c_cnt+1]->{'match'};

    while (/(.*?)$b{'chapters'}[$c_cnt+1]->{'match'}/sg && $b{'chapters'}[$c_cnt+1]->{'match'}
	  ){
	my $chapter=$1;
	my $title;
	if ($2){
	    $title=$2;
	} else {
	    $title=$b{'chapters'}[$c_cnt]->{match};
	}
	
#	$chapter=~s/$b{'chapters'}{'delete'}|$b{'chapters'}{$c_cnt}{match}//g;
	if ($chapter){
	    print $fh "<chapter>\n";
	    print $fh "<title>".&escape($title)."</title>\n";
	    while ($chapter=~/$b{'paragraph_match'}/sg) {
		my $para=$1;
		$para=~s/\n/ /g;
		if ($para=~m/\w/){
		    print $fh "    <para>".&escape($para)."</para>\n";
		}
	    }
	    print $fh &escape($chapter)."\n";
	    print $fh "</chapter>\n";
	}
	$c_cnt++;
    }
}


