use strict;
use vars qw($q);

use lib "/home/nas/web-app-framework/lib";
use Apache::Status;
use Apache::Session::Postgres;

use CGI::Minimal;
use CGI::Cookie;
use Class::Singleton;
use Time::CTime;
use OmniTurtle;
use OmniTurtle::CookieUtils;
use OmniTurtle::HandleErrors;
use OmniTurtle::UserGroups::Pages::Login;
use OmniTurtle::UserGroups::Pages::Settings;
use OmniTurtle::ErrorHandler;
use OmniTurtle::UserGroups::Postgresql;
use OmniTurtle::Template;
use OmniTurtle::Publish;
use HTML::Template;

use Apache::Session::Postgres;
use Apache::DBI;
my $db_name = 'slashdot-ng';
my $db_host = 'localhost';
my $db_user = 'nas';
my $db_pass = '';
my $data_source = "DBI:Pg:database=$db_name:host=$db_host";
Apache::DBI->connect_on_init("DBI:Pg:dbname=omniturtle", "nas", "");

1;
