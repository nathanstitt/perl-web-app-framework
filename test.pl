#!/usr/bin/perl

$string="/test/tesa/fa";

($len)=$string=~m|/(.*)?$|g;

#$countw += s/$word/$word/g;

print $len;

__END__
package A;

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


