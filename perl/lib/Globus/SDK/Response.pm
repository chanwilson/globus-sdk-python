package Globus::SDK::Response;
use v5.38;
use feature 'class';
no warnings 'experimental::class';
use JSON::PP;

class Globus::SDK::Response {
    field $http_response :param;
    field $parsed_json;

    ADJUST {
        my $headers = $http_response->{headers} // {};
        # HTTP::Tiny headers are usually lowercase, but let's be safe
        my ($content_type) = grep { defined } ($headers->{'content-type'}, $headers->{'Content-Type'});
        $content_type //= '';

        if ($content_type =~ /application\/json/i) {
            eval {
                $parsed_json = decode_json($http_response->{content});
            };
            if ($@) {
                warn "Failed to parse JSON response: $@";
            }
        }
    }

    method data() { return $parsed_json }
    method status() { return $http_response->{status} }
    method headers() { return $http_response->{headers} }
    method text() { return $http_response->{content} }
    method is_success() {
        return ($http_response->{status} >= 200 && $http_response->{status} < 300);
    }

    method get($key) {
        return undef unless ref $parsed_json eq 'HASH';
        return $parsed_json->{$key};
    }
}

1;
