package OmniTurtle::UserGroups;

use strict;
 
my $VERSION = '0.01';

use vars qw($configuration $sql);

sub new {
    my $self = shift;
    *configuration=shift;
    *sql=shift;
    bless { @_ }, $self;
}

sub DESTROY {
    my $self = shift;
    print "\nAlas, ", ref $self, " is now no longer with us\n";
}

sub  HasPerms {
    my ($self,$string) = @_;
}


1;
__END__
