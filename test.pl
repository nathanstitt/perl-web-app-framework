#!/usr/bin/perl -w

use strict;

my $string="<TMPL_INCLUDE NAME=\"filename.tmpl\" BODY=\'TE SST\' GLUE=red BARN=\"blue\"> fads";
print $string."\n";
while ($string=~s/
       \s*(?:
	(\w*)=
	   (?:
	    \"([^\">]*)\"
	    |
	    \'([^\'>]*)\'
	    |
	    ([\w]*)
	   )

	  )
       //sx){
  next if ($1 eq "NAME");
  print "$1 = ".($2 || $3 || $4)."\n";

}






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


