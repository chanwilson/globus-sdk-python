package Globus::SDK::BaseClient;
use v5.38;
use feature 'class';
no warnings 'experimental::class';
use Globus::SDK::Config;
use Globus::SDK::Transport;
use Globus::SDK::Response;
use Globus::SDK::Exception;

class Globus::SDK::BaseClient {
    field $base_url   :param = undef;
    field $authorizer :param = undef;
    field $transport  :param = undef;
    field $app_name   :param = undef;
    field $environment :param = undef;

    ADJUST {
        my $cfg = Globus::SDK::Config->new();
        $environment ||= $cfg->get_environment_name();

        # Resolve base_url if not provided
        if (!defined $base_url) {
            my $service_name = $self->service_name();
            if ($service_name && $service_name ne '_base') {
                $base_url = $cfg->get_service_url($service_name, $environment);
            } else {
                $base_url = '_base';
            }
        }

        if (!defined $transport) {
            $transport = Globus::SDK::Transport->new(
                user_agent => ($app_name ? "globus-sdk-perl/0.0.1/$app_name" : "globus-sdk-perl/0.0.1"),
                verify_ssl => $cfg->get_ssl_verify(),
                timeout    => $cfg->get_http_timeout(),
            );
        }
    }

    method service_name() { return '_base' }

    method get($path, %args) {
        return $self->request('GET', $path, %args);
    }

    method post($path, %args) {
        return $self->request('POST', $path, %args);
    }

    method put($path, %args) {
        return $self->request('PUT', $path, %args);
    }

    method delete($path, %args) {
        return $self->request('DELETE', $path, %args);
    }

    method patch($path, %args) {
        return $self->request('PATCH', $path, %args);
    }

    method request($method, $path, %args) {
        my $url;
        if ($path =~ /^https?:\/\//) {
            $url = $path;
        } else {
            $url = $base_url . ($path =~ /^\// ? '' : '/') . $path;
        }

        my %request_args = %args;
        $request_args{authorizer} //= $authorizer;

        my $res = $transport->request($method, $url, \%request_args);

        my $response = Globus::SDK::Response->new(http_response => $res);

        if (!$response->is_success()) {
            die Globus::SDK::APIException->new(
                http_status => $response->status(),
                code        => $response->get('code') // 'Error',
                messages_raw => [$response->get('message') // $response->text()],
                raw_body    => $response->text(),
            );
        }

        return $response;
    }
}

1;
