package Globus::SDK::AuthClient;
use v5.38;
use feature 'class';
no warnings 'experimental::class';
use Globus::SDK::BaseClient;

class Globus::SDK::AuthClient :isa(Globus::SDK::BaseClient) {
    method service_name() { return 'auth' }

    method userinfo() {
        return $self->get('/v2/oauth2/userinfo');
    }

    method get_identities(%args) {
        my %params;
        $params{usernames} = $args{usernames} if defined $args{usernames};
        $params{ids}       = $args{ids}       if defined $args{ids};
        $params{provision} = ($args{provision} ? 'true' : 'false') if defined $args{provision};

        return $self->get('/v2/api/identities', query_params => \%params);
    }
}

1;
