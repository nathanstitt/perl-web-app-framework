package OmniTurtle::Template;

##########################################################################################
# Copyright 2001, Nathan Stitt.  All rights reserved.
#
# This module is free software; you can redistribute it and/or modify it
# under the terms of either:
# a) the GNU General Public License as published by the Free Software
#   Foundation; either version 2, or (at your option) any later version,
# or
# b) the "Artistic License" which comes with this module.
#
# The most recent version and docs are available at:
# http://www.stitt.org/
##########################################################################################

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
    $self->{'root'}="";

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

sub root {
    my $self = shift;
    @_ ? $self->{'root'} = shift
	: $self->{'root'};
}

sub _set_root {
    my ($self,$template) = @_;
    if ($template=~m|^/|){
	return $template;
    } elsif ($self->{'root'}) {
	return $self->{'root'}.$template;
    } else {
	$self->{'error'}->log_error
	    (undef,"OmniTurtle::Template::_set_root $template doesn't start with a / and root was not set.",4,0);
    }
}

sub set {
    my ($self,$template) = @_;
    if ($template){
	my $include_handler = sub{
	    return ${$self->source(shift)};
	};
	my $template_source=$self->source($template);
	$self->{'template'} =
	    HTML::Template->new
		( scalarref		       => $template_source,
		  die_on_bad_params	       => 0,
		  strict		       => 0,
		  loop_context_vars	       => 1,
		  global_vars		       => 1,
		  include_handler	       => \&$include_handler,
		  include_set_vars	       =>1,
		);
	if ($self->{'template'}){
	    $self->{'template'}->param
		(tmpl_modified_date => $self->{'cache'}{$template}{'modified'});
	    return 1;
	} else {
	    return;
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
        return "(select $select from templates_names where length(tid) = $tid_length and name = $last)";
    } else {
        return "(select $select from templates_names where tid = '')";
    }
}

sub list {
    my ($self,$template) = @_;
    my ($sub_select,$tid_length,$name,$sqlstmt,%templates);
    my $uid = $self->{'sql'}->quote($self->{'perms'}->uid());
    if ($template){
	$sub_select= $self->_template_id_select('tid',$template);
    } else {
	$sub_select="''";
    }
    $sqlstmt="
        select 
            n.name as name,
	    template_id(n.id,$uid),
	    n.id,
	    (select modified from templates_text where id=
                     template_id(n.id,$uid) limit 1) as created,
	    permissions((select templates_text_perms.perm_object from 
                     templates_text_perms
		     where templates_text_perms.template_text_id = 
                             template_id(n.id,1)
		    ),1) as users_permissions
	from
	    templates_names n
	where
	    n.tid >!> $sub_select";
    if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	$sth->execute();
	while (my @row = $sth->fetchrow_array) {
	    # only return the template if the user has at least some permissions on it.
#	    if ($row[4]) {  
		$templates{$row[0]}={
				     'id'         => $row[1],
				     'master_id'  => $row[2],
				     'created'    => $row[3],
				     $self->{'perms'}->decode_permissions($row[4]),
				    };
	#    }
	}
	$sth->finish();
	return \%templates;
    } else {
	$self->{'error'}->log_error
	    ('Failed to retrieve template listings',
	     "OmniTurtle::Template::get_templates for $name, $sqlstmt" 
	     .$self->{'sql'}->errstr,2,1);
	return;
    }
}

sub text_id {
    my ($self,$template)=@_;
    if ($self->{'cache'}{$template}){
	return $self->{'cache'}{$template}{text_id};
    } else {
	$self->_load($template);
	if ($self->{'cache'}{$template}){
	    return $self->{'cache'}{$template}{text_id};
	} else {
	    return;
	}
    }
}

sub name_id {
    my ($self,$template)=@_;
    if ($self->{'cache'}{$template}){
	return $self->{'cache'}{$template}{name_id};
    } else {
	$self->_load($template);
	if ($self->{'cache'}{$template}){
	    return $self->{'cache'}{$template}{name_id};
	} else {
	    return;
	}
    }
}

sub source {
    my ($self,$template)=@_;
    if ($self->{'cache'}{$template}){
	return \$self->{'cache'}{$template}{text};
    } else {
	$self->_load($template);
	if ($self->{'cache'}{$template}){
	    return \$self->{'cache'}{$template}{text};
	} else {
	    return;
	}
    }
}

sub remove {
    my ($self,$template_text_id) = @_;
    my ($sqlstmt);
    if (!$template_text_id){
	$self->{'error'}->log_error
	    (undef,"OmniTurtle::Template::remove called incorectly,wrong paramters",0,0);
	return;
    }
    # start a transaction, probably don't need to do this, but I'm unsure
    # what happens if the big crash happens during a cascading delete.
    $self->{'sql'}->{AutoCommit} = 0;
    $template_text_id = $self->{'sql'}->quote($template_text_id);
    $sqlstmt="delete from templates_text where id=$template_text_id";
    if ( ! $self->{'sql'}->do($sqlstmt)){
	$self->{'sql'}->rollback();
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	$self->{'error'}->log_error
	    ('Could not remove template'
	     ,"OmniTurtle::Template::remove, $sqlstmt".
	     $self->{'sql'}->errstr,2,1);
	return;
    } else {
	$self->{'sql'}->commit; # commit the transaction
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	return 1;
    }
}


sub remove_all {
    my ($self,$name) = @_;
    my ($sqlstmt,$sub_stmt);
    if (!$name){
	$self->{'error'}->log_error
	    (undef,"OmniTurtle::Template::remove_all called incorectly,wrong paramters",0,0);
	return;
    }
    # start a transaction, probably don't need to do this, but I'm unsure
    # what happens if the big crash happens during a cascading delete.
    $self->{'sql'}->{AutoCommit} = 0;
    $sqlstmt="delete from templates_names where id=".
	$self->_template_id_select('id',$name);
    if ( ! $self->{'sql'}->do($sqlstmt)){
	$self->{'sql'}->rollback();
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	$self->{'error'}->log_error
	    ('Could not remove template'
	     ,"OmniTurtle::Template::remove_all, $sqlstmt".
	     $self->{'sql'}->errstr,2,1);
	return;
    } else {
	$self->{'sql'}->commit; # commit the transaction
	$self->{'sql'}->{AutoCommit} = 1; # turn AutoCommit back on.
	return 1;
    }
}

sub create {
    my ($self,$parent_name,$name) = @_;
    my ($Qname,$sqlstmt,$perm_id,$parent_perm_id,$sub_select,$uid,);
    unless ($name and $parent_name){
	$self->{'error'}->log_error
	    (undef,"OmniTurtle::Template::create called incorectly,wrong paramters"
	     ,0,0);
	return;
    }
    # the call to add_perm_object will only return the id if successfull
    # and will only be successfull if the user has perms to add an object.

    # Wrap the transaction into a eval block.
    eval {
	$self->{'sql'}->{AutoCommit} = 0; # start a transaction;
	$sub_select= $self->_template_id_select('id',$parent_name);
	$sqlstmt="select perm_object from templates_names_perms where template_names_id = $sub_select";
	$parent_perm_id=$self->{'sql'}->selectrow_array($sqlstmt);
	if (!$parent_perm_id){
	    $self->{'error'}->log_error
		('Could not create template'
		 ,"OmniTurtle::Template::create, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}
	$uid = $self->{'perms'}->uid();
	$perm_id=$self->{'perms'}->add_perm_object($name,$parent_perm_id);
	if ($perm_id) {
	    $perm_id = $self->{'sql'}->quote($perm_id);
	    $Qname = $self->{'sql'}->quote($name);
	    $sqlstmt="insert into templates_names (tid,name) values 
	       ((select templates_next_tid($sub_select)),
	       $Qname)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	    $sqlstmt="insert into templates_names_perms (
	        template_names_id,
	        perm_object
            ) values (
                currval('templates_names_seq'),
                currval('perm_objects_seq')
            )";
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

	    $sqlstmt="select tid from perm_objects where pid=
                  (select perm_object from templates_names_perms where template_names_id = $sub_select)";
	    my $parent_text_tid=$self->{'sql'}->selectrow_array($sqlstmt);
	    substr($parent_text_tid,3,1)=~s/0/1/;
	    $parent_text_tid = $self->{'sql'}->quote($parent_text_tid);
	    $sqlstmt="select pid from perm_objects where tid=$parent_text_tid";
	    $parent_text_tid=$self->{'sql'}->selectrow_array($sqlstmt);
	    $perm_id=$self->{'perms'}->add_perm_object($name,$parent_text_tid);
	    if ( ! $perm_id){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }


	    $sqlstmt="insert into templates_text_perms (
	        template_text_id,
	        perm_object
            ) values (
                currval('templates_names_seq'),
                currval('perm_objects_seq')
            )";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }


	    $sqlstmt="insert into templates_archives (template_text_id,version)
                      values ((select currval('templates_text_seq')),.1)";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }

	    $sqlstmt="insert into templates_groups (
                  templates_names_id,
                  templates_text_id,
                  gtid
            ) values (
                  currval('templates_names_seq'),
                  currval('templates_text_seq'),
                  ''
            )";
    	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }

	    $sqlstmt="insert into templates_includes (
                templates_names_id,templates_text_id
            ) values (
                currval('templates_names_seq'),
                currval('templates_text_seq'))";
	    if ( ! $self->{'sql'}->do($sqlstmt)){
		$self->{'error'}->log_error
		    ('Could not create template'
		     ,"OmniTurtle::Template::create, $sqlstmt".
		     $self->{'sql'}->errstr,2,1);
	    }
	} else {
	    $self->{'error'}->log_error
		('Access Denied',"OmniTurtle::Template::create",2,1);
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
    my ($self,$id,$template_name,$template) = @_;
    my ($uid,$sqlstmt);
    unless ($id and $template){
	$self->{'error'}->log_error
	    (undef,"OmniTurtle::Template::modify called incorectly, wrong paramters",0,0);
	return;
    }
    # Wrap the transaction into a eval block.
    eval {
	my $uid = $self->{'perms'}->uid();
	$self->{'sql'}->{AutoCommit} = 0; # start a transaction;

	$id = $self->{'sql'}->quote($id);

	# make an entry in the archive for this template.
	$sqlstmt="insert into templates_archives
           (template_text_id,version,created,template)
        values
           ($id,
           (select 
                version+CAST(.1 as numeric)
            from 
                templates_archives
            where 
                template_text_id=$id order by version desc limit 1) ,
                now(),
                (select template from templates_text where id = $id))";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->{'error'}->log_error
		('Could not add to archive'
		 ,"OmniTurtle::Template::modify, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}	
	# update the template itself
	my $Qtemplate = $self->{'sql'}->quote($template);
	$template=~s/\r//g;
	$sqlstmt  = "update templates_text set template = $Qtemplate where id = $id";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->{'error'}->log_error
		('Could not update template'
		 ,"OmniTurtle::Template::modify, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}

	# delete all template include info in preperation for recalcing it
	my $sub_select= $self->_template_id_select('id',$template_name);
	$sqlstmt="delete from templates_includes where 
             templates_text_id = $id and templates_names_id != $sub_select";
	if ( ! $self->{'sql'}->do($sqlstmt)){
	    $self->{'error'}->log_error
		('Could not set include information'
		 ,"OmniTurtle::Template::modify, $sqlstmt".
		 $self->{'sql'}->errstr,2,1);
	}
	# find any TMPL_INCLUDE's in the template.
	while ($template=~s/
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
	    $sqlstmt= $self->_template_id_select('id',($2 || $3 || $4),'id');
	    if ($sqlstmt){
		$sqlstmt="insert into templates_includes 
                 (templates_text_id,templates_names_id) values ($id,$sqlstmt)";
		if ( ! $self->{'sql'}->do($sqlstmt)){

		    $self->{'error'}->log_error
			('Could not set include information'
			 ,"OmniTurtle::Template::modify, $sqlstmt".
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
    my ($self,$template) = @_;
    if (!$template){
	$self->{'error'}->log_error
	    (undef,"OmniTurtle::Template::_load didn't get the template name!"
	     ,0,0);
	return;
    }
    $template=$self->_set_root($template);
    if ($self->{'cache'}{$template}{id}){

	return \$self->{'cache'}{$template}{text};
    } else {
	my $uid = $self->{'perms'}->uid();
	my $sub_select= $self->_template_id_select('id',$template);
	if (!$sub_select){
	    $self->{'error'}->log_error
		(undef,"OmniTurtle::Template::_load called couln't determine tempalte"
		 ,0,0);
	    return;
	}
	my $sqlstmt="
          select
	    template_path(n.tid) as name,
	    n.id as template_id,
            t.id as id,
            t.template as template,
            t.modified as modified
          from
	    templates_includes i,
            templates_names n,
            templates_text t
          where
            t.id=template_id(n.id,$uid)
          and
	    n.id=i.templates_names_id
          and
            i.templates_text_id=(
		select template_id(id,$uid) from templates_names where id = $sub_select
            )
        ";
	if ( my $sth = $self->{'sql'}->prepare($sqlstmt) ) {
	    $sth->execute();
	    while (my @row = $sth->fetchrow_array) {
		$self->{'cache'}{$row[0]}{name_id}=$row[1];
		$self->{'cache'}{$row[0]}{text_id}=$row[2];
		$self->{'cache'}{$row[0]}{text} = $row[3];
		$self->{'cache'}{$row[0]}{modified} = $row[4];
	    }
	    $sth->finish();
	    return \$self->{'cache'}{$template}{text};
	} else {
	    $self->{'error'}->log_error
		('Failed to retrieve template',
		 "OmniTurtle::Template::_load for $template, $sqlstmt" 
		 .$self->{'sql'}->errstr,2,1);
	    return;
	}
    }
}

1;
