package OmniTurtle::Templates;

use strict;
use OmniTurtle::Template::Pages::Index;

my $DEBUG = 1;

sub new {
    my $pkg = shift;

    my $class = ref( $pkg ) || $pkg;

    my $self = bless( {}, $class );

    my $Omni = OmniTurtle->instance();

    $Omni->{'sub_handlers'}->{'templates'} = "/templates";
    $self->{'pages'}->{'index'}=new OmniTurtle::Template::Pages::Index;
    return $self;
}

sub set_template  {
    my $self = shift;
    my $template=$self->_load_template(shift);
    if ($template){
	my $Omni = OmniTurtle->instance();
	$Omni->{'template'} =
	    HTML::Template->new( scalarref          => $template,
				 die_on_bad_params  => 0,
				 strict             => 0,
			       );
	if ($Omni->{'template'}){
	    return 1;
	} else {
	    return undef;
	}
    } else {
	return undef;
    }
}

sub get_templates{
  my ($self) =@_;
  my $Omni = OmniTurtle->instance();
  my $sth = $Omni->sql->prepare ("select name,template from templates");
  $sth -> execute;
  if ($Omni->sql->err){
      $Omni->error('Failed to retrieve users in group $gid'.$Omni->sql->errstr);
      return 0;
  } else {
      return $sth->fetchall_arrayref;
  }
}


sub _load_template {
    my $self = shift;
    my $template = shift;
    my $Omni = OmniTurtle->instance();
    $template = $Omni->sql->quote($template);
    my $sth = $Omni->sql->prepare("select template from templates where name = $template");
    $sth->execute() || $Omni->log_error('Could not load template!','Template is $template',2,1);
    my %perms;
    my ($template_text) = $sth->fetchrow_array;
    if ($template_text){
	return \$template_text;
    } else {
	return 0;
    }
}

1;
