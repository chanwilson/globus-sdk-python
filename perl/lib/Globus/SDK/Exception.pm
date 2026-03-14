package Globus::SDK::Exception;
use v5.38;
use feature 'class';
no warnings 'experimental::class';
use mro;

class Globus::SDK::Exception {
    field $message :param = 'An unknown Globus error occurred';
    method message() { return $message }
    method to_string() { return $message }
}

class Globus::SDK::UsageException :isa(Globus::SDK::Exception) {
}

class Globus::SDK::ValidationException :isa(Globus::SDK::Exception) {
}

class Globus::SDK::APIException :isa(Globus::SDK::Exception) {
    field $http_status :param;
    field $code :param = undef;
    field $request_id :param = undef;
    field $messages_raw :param = [];
    field $raw_body :param = undef;

    method http_status() { return $http_status }
    method code() { return $code }
    method request_id() { return $request_id }
    method raw_body() { return $raw_body }
    method messages() { return @$messages_raw }

    method message() {
        if (@$messages_raw) {
            return join("; ", @$messages_raw);
        }
        return $self->next::method();
    }
}

1;
