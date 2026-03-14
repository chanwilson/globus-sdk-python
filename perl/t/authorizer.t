use v5.38;
use Test::More;
use lib 'perl/lib';
use Globus::SDK::Authorizer;

my $acc = Globus::SDK::Authorizer::AccessToken->new(access_token => 'secret_token');
is($acc->get_authorization_header(), 'Bearer secret_token', 'AccessToken authorizer header');

my $null = Globus::SDK::Authorizer::Null->new();
is($null->get_authorization_header(), undef, 'Null authorizer header is undef');

done_testing();
