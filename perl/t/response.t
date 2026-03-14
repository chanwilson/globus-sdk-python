use v5.38;
use Test::More;
use lib 'perl/lib';
use Globus::SDK::Response;
use JSON::PP;

my $http_res = {
    status  => 200,
    headers => { 'content-type' => 'application/json' },
    content => encode_json({ foo => 'bar', list => [1, 2, 3] }),
};

my $res = Globus::SDK::Response->new(http_response => $http_res);

ok($res->is_success(), 'Response is successful');
is($res->status(), 200, 'Status is 200');
is($res->get('foo'), 'bar', 'get() works for top-level keys');
is_deeply($res->data()->{list}, [1, 2, 3], 'data() returns full parsed JSON');

my $text_res = {
    status  => 404,
    headers => { 'content-type' => 'text/plain' },
    content => 'Not Found',
};

my $res2 = Globus::SDK::Response->new(http_response => $text_res);
ok(!$res2->is_success(), '404 is not success');
is($res2->text(), 'Not Found', 'text() returns raw content');
is($res2->data(), undef, 'data() is undef for non-JSON content');

done_testing();
