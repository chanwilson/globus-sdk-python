use v5.38;
use Test::More;
use lib 'perl/lib';
use Globus::SDK::Config;

my $cfg = Globus::SDK::Config->new();

is($cfg->get_environment_name(), 'production', 'Default environment is production');

$ENV{GLOBUS_SDK_ENVIRONMENT} = 'preview';
is($cfg->get_environment_name(), 'preview', 'Environment can be overridden via ENV');

is($cfg->get_service_url('auth'), 'https://auth.preview.globus.org/', 'Auth URL for preview');
is($cfg->get_service_url('transfer'), 'https://transfer.api.preview.globus.org/', 'Transfer URL for preview');

$ENV{GLOBUS_SDK_SERVICE_URL_AUTH} = 'https://custom-auth.example.com/';
is($cfg->get_service_url('auth'), 'https://custom-auth.example.com/', 'Service URL can be overridden via ENV');

done_testing();
