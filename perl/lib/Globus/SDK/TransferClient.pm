package Globus::SDK::TransferClient;
use v5.38;
use feature 'class';
no warnings 'experimental::class';
use Globus::SDK::BaseClient;

class Globus::SDK::TransferClient :isa(Globus::SDK::BaseClient) {
    method service_name() { return 'transfer' }

    method get_endpoint($endpoint_id, %args) {
        return $self->get("/v0.10/endpoint/$endpoint_id", %args);
    }

    method operation_ls($endpoint_id, %args) {
        my $path = $args{path};
        my %params = %{$args{query_params} // {}};
        $params{path} = $path if defined $path;

        return $self->get("/v0.10/operation/endpoint/$endpoint_id/ls", query_params => \%params);
    }

    method get_submission_id(%args) {
        return $self->get("/v0.10/submission_id", %args);
    }

    method submit_transfer($data, %args) {
        if (!defined $data->{submission_id}) {
            my $res = $self->get_submission_id();
            $data->{submission_id} = $res->get('value');
        }
        return $self->post("/v0.10/transfer", data => $data, %args);
    }

    method submit_delete($data, %args) {
        if (!defined $data->{submission_id}) {
            my $res = $self->get_submission_id();
            $data->{submission_id} = $res->get('value');
        }
        return $self->post("/v0.10/delete", data => $data, %args);
    }

    method get_task($task_id, %args) {
        return $self->get("/v0.10/task/$task_id", %args);
    }

    method cancel_task($task_id, %args) {
        return $self->post("/v0.10/task/$task_id/cancel", %args);
    }

    method task_list(%args) {
        return $self->get("/v0.10/task_list", %args);
    }
}

1;
