package OmniTurtle::SQL;

use strict;
 
my $VERSION = '0.01';

use vars qw($configuration);

sub new {
    my $self = shift;
    *configuration=shift;
    bless { @_ }, $self;
}

sub DESTROY {
    my $self = shift;
    print "\nAlas, ", ref $self, " is now no longer with us\n";
}

sub  Widget {
    my ($self,$string) = @_;
    print $configuration->Database_Name;
}


1;
__END__
