package OmniTurtle::Template::Pages::Modify;

##########################################################################################
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################

use strict;
my $VERSION = '0.4';

sub new {
    my $pkg = shift;
    my $class = ref( $pkg ) || $pkg;
    my $self = bless( {}, $class );
    $self->{'description'}="Modify Template";
    return $self;
}

sub handler {
    my $self = shift;

    my $Omni = OmniTurtle->instance();

    my $path = $Omni->{'request'};

    $Omni->template->set('/template.modify');

    if ($Omni->cgi->param('template_text') && $Omni->cgi->param('text_id') ){
      $Omni->template->modify($Omni->cgi->param('template'),$Omni->cgi->param('text_'));
      $Omni->template->param(message => 'Template modified!');
    }

    $Omni->cgi->set_header();

    my $template=$Omni->template->source($path);

    my $text_id=$Omni->template->text_id($path);

    $Omni->template->param
      (
       template_text => $$template,
       template_name => "$path",
       text_id => $text_id,
      );



}

1;
