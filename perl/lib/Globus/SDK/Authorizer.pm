package Globus::SDK::Authorizer;
use v5.38;
use feature 'class';
no warnings 'experimental::class';

class Globus::SDK::Authorizer {
    method get_authorization_header() { return undef }
    method handle_missing_authorization() { return 0 }
}

class Globus::SDK::Authorizer::AccessToken :isa(Globus::SDK::Authorizer) {
    field $access_token :param;
    field $header_val;

    ADJUST {
        $header_val = "Bearer $access_token";
    }

    method get_authorization_header() {
        return $header_val;
    }
}

class Globus::SDK::Authorizer::Null :isa(Globus::SDK::Authorizer) {
    method get_authorization_header() {
        return undef;
    }
}

1;
