package My::Exceptions

use vars qw/@ISA @EXPORT $AUTOLOAD/;
use Exporter;
@ISA = 'Exporter';
@EXPORT = qw/die/;
  
sub die (@);
  
sub import {
    my $pkg = shift;
    # allow "use My::Exception 'die';" to mean import locally only
    $pkg->export('CORE::GLOBAL', 'die') unless @_;
  Exporter::import($pkg,@_);
}
    
sub die (@) {
    if (!ref($_[0])) {
      CORE::die My::Exception->UnCaught(text => join('', @_));
    }
  CORE::die $_[0];
}
  
{
    package My::Exception::UnCaught;
    use overload '""' => sub { shift->{text} } ; 
}
  
sub AUTOLOAD {
    no strict 'refs', 'subs';
    if ($AUTOLOAD =~ /.*::([A-Z]\w+)$/) {
	my $exception = $1;
	*{$AUTOLOAD} = 
	    sub {
		shift;
		my ($package, $filename, $line) = caller;
		push @_, caller => {
		    package => $package,
		    filename => $filename,
		    line => $line,
		};
		bless { @_ }, "My::Exception::$exception"; 
	    };
            goto &{$AUTOLOAD};
        } else {
            die "No such exception class: $AUTOLOAD\n";
        }
}
  
  1;
