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

    $self->{'perms'}=$Omni->{'perms'};

    $self->{'cache'}={};

    $Omni->{'sub_handlers'}->{'template'} = "/templates";
    $self->{'pages'}->{'index'}=new OmniTurtle::Template::Pages::Index;
    $self->{'pages'}->{'modify'}=new OmniTurtle::Template::Pages::Modify;
    return $self;
}


sub param {
    my $self = shift;
    if ($self->{'template'}){
	return $self->{'template'}->param(@_);
    } else {
	return undef;
    }
}

sub output {
    my $self = shift;
    if ($self->{'template'}){
	return $self->{'template'}->output(@_);
    } else {
	return undef;
    }
}

sub query {
    my $self = shift;
    if ($self->{'template'}){
	return $self->{'template'}->query(@_);
    } else {
	return undef;
    }
}

sub clear_params {
    my $self = shift;
    if ($self->{'template'}){
	return $self->{'template'}->clear_params(@_);
    } else {
	return undef;
    }
}
sub test {
  my $self=shift;
  return "hello, this is a test\n";
}

sub set  {
    my $self = shift;
    my $template=$self->_load(shift);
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

sub list {
    my $self = shift;
    my ($tid_length,$name,$sqlstmt,%templates);
    my $template = shift; 
    my $uid = $self->{'sql'}->quote($self->{'perms'}->uid());
    $tid_length=$template=~s|/|/|g; # quick hack to get len of tid.
    $tid_length*=2;
    $template=~s|^/||;
    if ($template){
	my ($last) = $template=~m|^.*/(.*)$|g;
	$last=$template if (!$last);
	$last = $self->{'sql'}->quote($last);
	$sqlstmt = "(select tid from template where  length(tid) = $tid_length and name = $last)";
    } else {
	$sqlstmt="''";
    }
    $sqlstmt="
        select 
            m.name as name,
	    template_id(m.id,1),
	    m.id,
	    (select created from templates_archive where temp_id=template_id(m.id,$uid) 
                    order by version desc limit 1) as created,
	    permissions((select templates_perms.perm_object from templates_perms 
		     where templates_perms.template = template_id(m.id,$uid)
		    ),$uid) as users_permissions
	from
	    template m
	where
	    m.tid >!> $sqlstmt
    ";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth->execute();
	while (my @row = $sth->fetchrow_array) {
#	    if ($row[4]>0) {  # only return the template if the user has at least some permissions on it.
		$templates{$row[0]}={
				     'id'         => $row[1],
				     'master_id'  => $row[2],
				     'created'    => $row[3],
				     $self->{'perms'}->decode_permissions($row[4]),
				    };
#	    }
	}
	$sth->finish();
	return \%templates;
    } else {
	$self->error->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Template::get_templates for $name, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub source {
    my ($self,$template)=@_;
    my ($tid_length,$name,$sqlstmt,%template);
    my $uid = $self->{'sql'}->quote($self->{'perms'}->uid());
warn $template;
    $tid_length=$template=~s|/|/|g; # quick hack to get len of tid.
    $tid_length*=2;
    $template=~s|^/||;
    if ($template){
	my ($last) = $template=~m|^.*/(.*)$|g;
	$last=$template if (!$last);
	$last = $self->{'sql'}->quote($last);
	$sqlstmt = "(select tid from template where length(tid) = $tid_length and name = $last)";
    } else {
	$sqlstmt="''";
    }
    $sqlstmt="
        select  
            m.name as name, 
	    (select template from templates_text where id=template_id(m.id,$uid)) as template, 
            template_id(m.id,$uid),
	    m.id, 
	    (select created from templates_archive where temp_id=template_id(m.id,$uid)  
                    order by version desc limit 1) as created, 
	    permissions((select templates_perms.perm_object from templates_perms  
		     where templates_perms.template = template_id(m.id,$uid) 
		    ),$uid) as users_permissions 
	from 
	    template m 
	where
            m.tid = $sqlstmt
	";
warn $sqlstmt;
	if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	    $sth->execute();
	    my @row = $sth->fetchrow_array;
	    %template=(
		       'name'       => $row[0],
		       'template'   => $row[1],
		       'master_id'  => $row[2],
		       'created'    => $row[3],
		       $self->{'perms'}->decode_permissions($row[4]),
		      );
	    $sth->finish();
	    return \%template;
	} else {
	    $self->error->log_error
		('Failed to retrieve template',
		 "OmniTurtle::Template::template for $template, $sqlstmt" 
		 .$self->{'sql'}->errstr,2,1);
	    return;
	}
}

sub update {
    my $self = shift;
    my (%params) = @_;
    my $uid
    if (
	(($params{'type'} ne 'user') or ($params{'type'} ne 'group') or ($params{'type'} ne 'site'))
	or (!$params{'template'})
	or (!$params{'name'})
       ){
	$self->error->log_error
	    (undef,"OmniTurtle::Template::modify called incorectly, wrong paramters",0,0);
    }
    
    $tid_length=$params{'name'}=~s|/|/|g; # quick hack to get len of tid.
    $tid_length*=2;
    $template=~s|^/||;
    if ($template){
	my ($last) = $template=~m|^.*/(.*)$|g;
	$last=$template if (!$last);
	$last = $self->{'sql'}->quote($last);
	$sqlstmt = "(select tid from template where length(tid) = $tid_length and name = $last)";
    } else {
	$sqlstmt="''";
    }
    my ($uid,$gid) = (' ',' ');
    if ($params{'type'} eq 'user'){
	$uid=$self->{'perms'}->uid();
    } elsif $params{'type'} eq 'group') {
	$gid = $self->{'perms'}->gid();
    }
    
    $sqlstmt="update templates_text set (
       temp_id,uid,gtid,template
   ) values (
       (select template_id(id) from template where tid = $sqlstmt),$gid,$params{'template'})";




    # First find any TMPL_INCLUDE's in the template.

    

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

		    print "$1 = ".($2 || $3 || $4)."\n";
}


  my $Omni = OmniTurtle->instance();
  $name=$Omni->sql->quote($name);
  $text=$Omni->sql->quote($text);
  $text=~s/\r//g;
  $Omni->sql->do("update templates set template=$text where name=$name");
}



sub _load {
    my $self = shift;
    my $template = shift;
    if ($self->{'cache'}{$template}{id}){
      return \$self->{'cache'}{$template}{text};
    } else { #$self->{'perms'}->uid()
	my $uid = $self->{'sql'}->quote('');
	$self->{'error'}->log_error
	    (undef,
	     "OmniTurtle::Template::_load missed cache for $template",0,0);
	my $name;
	$template=~s#^/##;
	my @path = split('/', $template);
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
	    m.id as template_id,
            t.id as id,
            t.template as template 
          from
	    templates_includes i,
            template m,
            templates_text t
          where
            t.id=template_id(m.id,$uid)
          and
	    m.id=i.included
          and
            i.temp_id=(
		select template_id(template.id,$uid) from template where id = ($sqlstmt)
            )
        ";
	if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	    $sth->execute();
	    while (my @row = $sth->fetchrow_array) {
		$self->{'cache'}{$row[0]}{id}=$row[1];
		$self->{'cache'}{$row[0]}{template}=$row[2];
		$self->{'cache'}{$row[0]}{text} = $row[3];
	    }
	    $sth->finish();
	    return \$self->{'cache'}{'/'.$template}{text};
	} else {
	    $self->error->log_error
		('Failed to retrieve template',
		 "OmniTurtle::Template::_load for $template, $sqlstmt" 
		 .$self->{'sql'}->errstr,2,1);
	    return;
	}
    }
}

1;
