#!/usr/bin/perl -w

use strict;

use DBD::Pg;
my $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "nas", "") || die "can't connect!";

__END__
my %strings;
my $match="fa";
print "matching $match\n";
$strings{fa}="/test/boo/faf?fasd";
$strings{fag}="/test/boo/fa/ftest";
$strings{ftg}="/test/boo/fa";
foreach my $string (keys %strings){
    print "$strings{$string}\t";
$strings{$string}=~s|/test/boo/||;
print $strings{$string};
    if ($strings{$string}=~m/^$match([?\/]|$)/){
	print "\tMATCH!";
    }
    print "\n";
}

__END__
#print $string."\n";
while ($string=~s/
       <(?:!--\s*)?
       \/?[Tt][Mm][Pp][Ll]_[Ii][Nn][Cc][Ll][Uu][Dd][Ee]
    \s*
    # NAME attribute
   (?:
      ([Nn][Aa][Mm][Ee])
      \s*=\s*
     (?:
          "([^">]*)" # $4 => double-quoted NAME value "
      |
          '([^'>]*)' # $5 => single-quoted NAME value
      |
	  ([^\s=>]*)  # $6 => unquoted NAME value
     )
  )
  .*?
      (?:--)?>
//sx){

#next if ($1 ne 'NAME');

		    print "$1 = |".($2 || $3 || $4)."|\n";
}

print $string;




__END__

 $string="<TMPL_INCLUDE NAME=\"filename.tmpl\" BODY=TEST GLUE=red> fads \n";
package A;
	   (?
	    \"([^\">]*)\"
	    |
	    \'([^\'>]*)\'
	    |
	    ([\w]*)
	   )
sub new {
    my $self = bless( {}, shift );
    $self->{'test'}=new B;
    return $self;
}

sub test { return $_[0]->{'test'};      }

package B;

sub new {  return  bless( {}, shift );  }

sub dummy {   return 1;  }

package main;

use strict;
use Benchmark;

timethese (100,{
		 as_sub => q{
			     my $t= new A;
			     for (my $i=0; $i < 10000; $i++){ $t->test->dummy(); }
			    },
		 direct => q{
			     my $t= new A;
			     for (my $i=0; $i < 10000; $i++){ $t->{'test'}->dummy(); }
			    },
})


