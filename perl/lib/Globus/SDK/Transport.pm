package Globus::SDK::Transport;
use v5.38;
use feature 'class';
no warnings 'experimental::class';
use HTTP::Tiny;
use JSON::PP;

class Globus::SDK::Transport {
    field $http;
    field $user_agent :param = 'globus-sdk-perl/0.0.1';
    field $verify_ssl :param = 1;
    field $timeout    :param = 60;

    ADJUST {
        $http = HTTP::Tiny->new(
            agent => $user_agent,
            verify_SSL => $verify_ssl,
            timeout => $timeout,
        );
    }

    method request($method, $url, $args) {
        my $headers = $args->{headers} // {};
        my $params  = $args->{query_params};
        my $data    = $args->{data};
        my $authorizer = $args->{authorizer};

        if ($authorizer) {
            my $auth_header = $authorizer->get_authorization_header();
            if ($auth_header) {
                $headers->{Authorization} = $auth_header;
            }
        }

        # Handle query params using HTTP::Tiny's utility method
        if ($params && keys %$params) {
            $url .= ($url =~ /\?/ ? '&' : '?') . HTTP::Tiny->www_form_urlencode($params);
        }

        my %options = (
            headers => $headers,
        );

        if (defined $data) {
            if (ref $data) {
                $options{content} = encode_json($data);
                $headers->{'content-type'} //= 'application/json';
            } else {
                $options{content} = $data;
            }
        }

        return $http->request($method, $url, \%options);
    }
}

1;
