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

    $self->{'sql'}=$Omni->sql();

    $self->{'user'}=$Omni->{'user'};

    $self->{'error'}=$Omni->{'error'};

    $self->{'cache'}={};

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
sub test {
  my $self=shift;
  return "hello, this is a test\n";
}

sub set_template  {
    my $self = shift;
    my $template=$self->_load_template(shift);
    if ($template){
      my $rs = sub {
	my $self=shift;
	my $Omni = OmniTurtle->instance();
	return $Omni->template->test()."hello \n";
      };
      $self->{'template'} =
	    HTML::Template->new( scalarref          => $template,
				 die_on_bad_params  => 0,
				 strict             => 0,
				 loop_context_vars  => 1,
                                 global_vars        => 1,
				 include_handler    => \&$rs,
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
    if ($self->{'cache'}{$template}{id}){
      return \$self->{'cache'}{$template}{text};
    } else {
      $self->{'error'}->log_error
	(undef,
	   "OmniTurtle::Template::_load_template missed cache for $template",0,0);
      my $name;
      my $temp=$template;
      $temp=~s/^\///;
      my @path = split('/', $temp);
      my $first = $self->{'sql'}->quote(shift @path);
      my $sqlstmt = "select id from template where (tid >>> 
         (select tid from template where name = $first) or name = $first)";
      foreach (@path){
	$name=$self->{'sql'}->quote($_);
	$sqlstmt.=" and (tid >>> 
         (select tid from template where name = $name) or name = $name)";
      }
      $sqlstmt="
        select
	  template_path(m.tid) as name,
	  i.included as template_id,
          t.id as id,
          t.template as template 
        from
	  templates_includes i,
          template m,
          templates_text t
        where
          t.id=template_id(i.included,1)
        and
	  m.id=i.included
        and
 	  i.temp_id=(
		select template_id(template.id,1) from template where id = ($sqlstmt)
	  )
      ";
      warn $sqlstmt;
      if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
        $sth->execute();
	while (my @row = $sth->fetchrow_array) {
	  $self->{'cache'}{$row[0]}{id}=$row[1];
	  $self->{'cache'}{$row[0]}{template}=$row[2];
	  $self->{'cache'}{$row[0]}{text} = $row[3];
	}
	$sth->finish();
	return \$self->{'cache'}{$template}{text};
      } else {
	$self->error->log_error
	  ('Failed to retrieve template',
	   "OmniTurtle::Template::_load_template for $template, $sqlstmt" 
	   .$self->{'sql'}->errstr,2,1);
	return;
      }
   }

}

1;
