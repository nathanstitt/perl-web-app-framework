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
    $Omni->template->set_template('template.modify');
    if ($Omni->cgi->param('template_text') && $Omni->cgi->param('template') ){
      $Omni->template->update_template($Omni->cgi->param('template'),$Omni->cgi->param('template_text'));
      $Omni->template->param(message => 'Template modified!');
    }

    $Omni->cgi->set_header();

    my @loop_data=();
    my @row=();

    my $template_name=$Omni->template->get_template($Omni->cgi->param('template'));

    $Omni->template->param(template_text => $template_name);
    $Omni->template->param(template_name => $Omni->cgi->param('template'));

}

1;
