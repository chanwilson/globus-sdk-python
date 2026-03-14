package Globus::SDK::Config;
use v5.38;
use feature 'class';
no warnings 'experimental::class';

class Globus::SDK::Config {
    our $ENVNAME_VAR = "GLOBUS_SDK_ENVIRONMENT";
    our $HTTP_TIMEOUT_VAR = "GLOBUS_SDK_HTTP_TIMEOUT";
    our $SSL_VERIFY_VAR = "GLOBUS_SDK_VERIFY_SSL";

    our %ENV_CONFIGS = (
        production => { domain => "globus.org" },
        preview    => { domain => "preview.globus.org" },
        sandbox    => { domain => "sandbox.globuscs.info" },
        integration => { domain => "integration.globuscs.info" },
        test       => { domain => "test.globuscs.info" },
        staging    => { domain => "staging.globuscs.info" },
    );

    our %SPECIAL_URLS = (
        production => {
            nexus => "https://nexus.api.globusonline.org/",
            timer => "https://timer.automate.globus.org/",
            flows => "https://flows.automate.globus.org/",
            actions => "https://actions.automate.globus.org/",
        }
    );

    method get_environment_name() {
        return $ENV{$ENVNAME_VAR} || "production";
    }

    method get_http_timeout() {
        return $ENV{$HTTP_TIMEOUT_VAR} // 60.0;
    }

    method get_ssl_verify() {
        my $val = $ENV{$SSL_VERIFY_VAR} // 1;
        if ($val =~ /^(?:0|no|false|off)$/i) {
            return 0;
        }
        return $val;
    }

    method get_service_url($service, $environment = undef) {
        $environment ||= $self->get_environment_name();

        my $env_var = "GLOBUS_SDK_SERVICE_URL_" . uc($service);
        return $ENV{$env_var} if defined $ENV{$env_var};

        if ($SPECIAL_URLS{$environment} && $SPECIAL_URLS{$environment}{$service}) {
            return $SPECIAL_URLS{$environment}{$service};
        }

        my $conf = $ENV_CONFIGS{$environment} or die "Unrecognized environment '$environment'";
        my $domain = $conf->{domain};

        if ($service eq "auth" || $service eq "app") {
            return "https://$service.$domain/";
        }

        if ($service =~ /^(?:actions|flows|timer)$/) {
             return "https://$environment.$service.automate.globus.org/";
        }

        return "https://$service.api.$domain/";
    }
}

1;
