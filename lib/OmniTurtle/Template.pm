package OmniTurtle::Template;

use strict;
use OmniTurtle::Template::Pages::Index;
use  OmniTurtle::Template::Pages::Modify;
my $DEBUG = 1;

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    my $Omni = OmniTurtle->instance();
    $Omni->{'sub_handlers'}->{'template'} = "/templates";
    $self->{'pages'}->{'index'}=new OmniTurtle::Template::Pages::Index;
    $self->{'pages'}->{'modify'}=new OmniTurtle::Template::Pages::Modify;
    return $self;
}

sub template    { return $_[0]->{'template'}; }

sub param {
    my $self = shift;
    if ($self->template){
	return $self->template->param(@_);
    } else {
	return undef;
    }
}

sub output {
    my $self = shift;
    if ($self->template){
	return $self->template->output(@_);
    } else {
	return undef;
    }
}

sub query {
    my $self = shift;
    if ($self->template){
	return $self->template->query(@_);
    } else {
	return undef;
    }
}

sub clear_params {
    my $self = shift;
    if ($self->template){
	return $self->template->clear_params(@_);
    } else {
	return undef;
    }
}

sub set_template  {
    my $self = shift;
    my $template=$self->_load_template(shift);
    if ($template){
	my $Omni = OmniTurtle->instance();
	$self->{'template'} =
	    HTML::Template->new( scalarref          => $template,
				 die_on_bad_params  => 0,
				 strict             => 0,
				 loop_context_vars  => 1,
                                 global_vars        => 1,
			       );
	if ($self->{'template'}){
	    return 1;
	} else {
	    return undef;
	}
    } else {
	return undef;
    }
}

sub get_templates {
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

sub get_template {
  my ($self,$name) =@_;
  my $Omni = OmniTurtle->instance();
  $name=$Omni->sql->quote($name);
  my $template = $Omni->sql->selectrow_array("select template from templates where name=$name");
  return $template;
}

sub update_template {
  my ($self,$name,$text) = @_;
  my $Omni = OmniTurtle->instance();
  $name=$Omni->sql->quote($name);
  $text=$Omni->sql->quote($text);
  $text=~s/\r//g;
  $Omni->sql->do("update templates set template=$text where name=$name");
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
