package OmniTurtle::Config;
use strict;
use vars qw(%configuration);

my $VERSION = '0.01';

my %configuration = (
      # All the configs go here

      Database_Host       =>         'localhost',
      Database_User       =>         'web',
      Database_Password   =>         'nejiwj9',
      Database_Name       =>         'test',
      Database_Options    =>         '',
      Database_Port       =>         '',
      Database_TTY        =>         '',

      array_var  => [qw(foo bar)],
          
      hash_var   => {
	  foo => 'Foo',
	  bar => 'BARRR',
      }
);

1;

__END__
