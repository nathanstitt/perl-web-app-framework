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

# a generic function that when passed the path+name of a template
# will return a sql statement to find the id.  It does this rather
# than doing the select itself, as the sql statement is often used
# in sub selects and such.
sub _template_id_select {
    my ($self,$select,$template) = @_;
    return if (!$template);
    my ($sqlstmt);
    my $tid_length=$template=~s|/|/|g; # quick hack to get len of tid.
    $tid_length*=2;
    $template=~s|^/||;
    if ($template){
	my ($last) = $template=~m|^.*/(.*)$|g;
	$last=$template if (!$last);
	$last = $self->{'sql'}->quote($last);
	return "(select $select from template where length(tid) = $tid_length and name = $last)";
    } else {
	return;
    }
}

sub list {
    my $self = shift;
    my $template = shift;
    my ($tid_length,$name,$sqlstmt,%templates);
    my $uid = $self->{'sql'}->quote($self->{'perms'}->uid());
    $tid_length=$template=~s|/|/|g; # quick hack to get len of tid.
    $tid_length*=2;
    $template=~s|^/||;
    my $sub_select= $self->_template_id_select($template);
    if ($sub_select){
	$sub_select="($sub_select)";
    } else {
	$sub_select= '';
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
	    m.tid >!> $sub_select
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

sub create {
    my ($self,$parent_id,$name) = @_;
    my ($sqlstmt,$perm_id);
    unless ($name and $parent_id){
	$self->error->log_error
	    (undef,"OmniTurtle::Template::create called incorectly,wrong paramters"
	     ,0,0);
	return;
    }
    # the call to add_perm_object will only return the id if successfull
    # and will only be successfull if the user has perms to add an object.

    # Wrap the transaction into a eval block.
    eval {
	$self->{'sql'}->{AutoCommit} = 0; # start a transaction;
	my $uid = $self->{'perms'}->uid();
	my $perm_id=$self->{'perms'}->add_perm_object($name,66);
	if ($perm_id) {
	    $perm_id = $self->{'sql'}->quote($perm_id);
	    $name = $self->{'sql'}->quote($name);
	    $parent_id = $self->{'sql'}->quote($parent_id);
	    $sqlstmt="insert into templates_names (tid,name) values 
	       ((select templates_names_next_tid($parent_id)),
	       $name)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	    $sqlstmt="insert into templates_text (template) values (null)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	    $sqlstmt="insert into templates_users(
               templates_names_id,templates_text_id,uid
            ) values (
               (select currval('templates_names_seq')),
               (select currval('templates_text_seq')),
               $uid)";
    	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	    $sqlstmt="insert into templates_includes (
                templates_names_id,templates_text_id
            ) values (
                (select currval('templates_names_seq')),
                (select currval('templates_text_seq')))";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	    $sqlstmt="insert into templates_perms (
                template_text_id,perm_object
            ) values (
                (select currval('templates_text_seq')),$perm_id
            )";
    	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	} else {
	    $self->{'error'}->log_error
		('Access Denied',"OmniTurtle::UserGroups::Template::create",2,1);
	    $self->{'sql'}->rollback();
	    $self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	}
    };
    if ( $@ ) {
	$self->{'sql'}->rollback();
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	$self->{'error'}->log_error
	    ('Could not create template'
	     ,"OmniTurtle::Template::create, $sqlstmt".
	     $self->{'sql'}->errstr,2,1);
	return;
    } else {
	$self->{'sql'}->commit; # commit the transaction
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	return 1;
    }
}

sub modify {
    my $self = shift;
    my (%params) = @_;
    my ($uid,$sqlstmt);
    unless (
	    $params{'type'}
	    and $params{'template'}
	    and $params{'name'}
	    and $params{'id'}
	   ){
	$self->error->log_error
	    (undef,"OmniTurtle::Template::modify called incorectly, wrong paramters",0,0);
	return;
    }
    # Wrap the transaction into a eval block.
    eval {
	$self->sql->{AutoCommit} = 0; # start a transaction;

	# update the template itself
	$sqlstmt  = "update templates_text template = 
          $params{'template'} where id = $params{'id'}";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->{'error'}->log_error
		('Could not update template'
		 ,"OmniTurtle::UserGroups::Template::modify, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}

	# make an entry in the archive for this template.
	$sqlstmt="insert into templates_archive 
           (temp_id,version,created,template)
        values
           ($params{'id'},
           (select 
                version+CAST(.1 as numeric) 
            from 
                templates_archive
            where 
                temp_id=$params{'id'} order by version desc limit 1),
           now(),$params{'template'})";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->{'error'}->log_error
		('Could not add to archive'
		 ,"OmniTurtle::UserGroups::Template::modify, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}

	# delete all template include info in preperation for recalcing it
	$sqlstmt="delete from templates_included where temp_id = $params{'id'}";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->{'error'}->log_error
		('Could not set include information'
		 ,"OmniTurtle::UserGroups::Template::modify, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}
	# find any TMPL_INCLUDE's in the template.
	while ($params{'template'}=~s/
	   <(?:!--\s*)?
	   \/?[Tt][Mm][Pp][Ll]_[Ii][Nn][Cc][Ll][Uu][Dd][Ee]
	   \s*
	   # NAME attribute
	   (?:
	    ([Nn][Aa][Mm][Ee])
	    \s*=\s*
	    (?:
	     \"([^\">]*)\" # $4 => double-quoted NAME value "
	     |
	     \'([^\'>]*)\' # $5 => single-quoted NAME value
	     |
	     ([^\s=>]*)  # $6 => unquoted NAME value
	    )
	   )
	   .*?
	   (?:--)?>
	   //sx){
	    next if ($1 ne 'NAME'); # just in case we ran into some garbage :)
	    $sqlstmt= $self->_template_id_select(($2 || $3 || $4),'id');
	    if ($sqlstmt){
		$sqlstmt="insert into templates_included 
                 (temp_id,included) values ($params{'id'},($sqlstmt))";
		if ( ! $self->{'sql'}->do($_)){
		    $self->{'error'}->log_error
			('Could not set include information'
			 ,"OmniTurtle::UserGroups::Template::modify, $sqlstmt".
			 $self->{'sql'}->errstr,2,1);
		}
	    }
	}
	# finish eval block
    };
    if ( $@ ) {
	$self->{'sql'}->rollback();
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	return;
    } else {
	$self->{'sql'}->commit; # commit the transaction
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	return 1;
    }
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
