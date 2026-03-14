use v5.38;
use Test::More;
use lib 'perl/lib';
use Globus::SDK::TransferClient;

# Mock transport
package MockTransport {
    use feature 'class';
    no warnings 'experimental::class';
    class MockTransport {
        field $last_request;
        field $responses :param = [];
        method last_request() { return $last_request }
        method request($method, $url, $args) {
            $last_request = { method => $method, url => $url, %$args };
            my $res = shift @$responses // {
                status => 200,
                headers => { 'content-type' => 'application/json' },
                content => '{}',
            };
            return $res;
        }
    }
}

my $responses = [
    {
        status => 200,
        headers => { 'content-type' => 'application/json' },
        content => '{"value": "mock_sub_id"}',
    },
    {
        status => 202,
        headers => { 'content-type' => 'application/json' },
        content => '{"task_id": "mock_task_id"}',
    }
];

my $transport = MockTransport->new(responses => $responses);
my $client = Globus::SDK::TransferClient->new(
    transport => $transport,
    base_url => 'https://transfer.example.com'
);

my $res = $client->submit_transfer({
    source_endpoint => 'src_id',
    destination_endpoint => 'dest_id',
    DATA => []
});

is($res->status(), 202, 'Submit transfer success');
is($res->get('task_id'), 'mock_task_id', 'Correct task_id returned');

my $req = $transport->last_request();
is($req->{method}, 'POST', 'submit_transfer uses POST');
is($req->{data}->{submission_id}, 'mock_sub_id', 'Submission ID was automatically fetched and included');

done_testing();
