#!/usr/bin/perl -w

use strict;

my $string="<TMPL_INCLUDE NAME=\"filename.tmpl\" BODY=\'TE SST\' GLUE=red BARN=\"blue\">

 fads
NAME=\"oops.tmpl\"
blah

asdf
<TMPL_INCLUDE NAME=\"test.tmpl\" BODY=\'TE SST\'  reS=ga GLUE=red BARN=\"blue\ GLUE=red>

cgfds
";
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


