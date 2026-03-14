use v5.38;
use Test::More;
use lib 'perl/lib';
use Globus::SDK::AuthClient;
use Globus::SDK::Authorizer;

# Mock transport
package MockTransport {
    use feature 'class';
    no warnings 'experimental::class';
    class MockTransport {
        field $last_request;
        method last_request() { return $last_request }
        method request($method, $url, $args) {
            # In BaseClient, we call $transport->request($method, $url, \%request_args)
            # So $args is a hash reference.
            $last_request = { method => $method, url => $url, %$args };
            return {
                status => 200,
                headers => { 'content-type' => 'application/json' },
                content => '{}',
            };
        }
    }
}

my $transport = MockTransport->new();
my $client = Globus::SDK::AuthClient->new(
    transport => $transport,
    base_url => 'https://auth.example.com'
);

$client->userinfo();
my $req = $transport->last_request();
is($req->{method}, 'GET', 'userinfo uses GET');
is($req->{url}, 'https://auth.example.com/v2/oauth2/userinfo', 'userinfo URL');

$client->get_identities(usernames => 'foo@example.com', provision => 1);
$req = $transport->last_request();
is($req->{method}, 'GET', 'get_identities uses GET');
# BaseClient passes %args to transport, which includes query_params
ok(exists $req->{query_params}, 'query_params passed to transport');
is($req->{query_params}->{usernames}, 'foo@example.com', 'username in query_params');
is($req->{query_params}->{provision}, 'true', 'provision in query_params');

done_testing();
