complete -c devtunnel -f

function __fish_devtunnel_root_command
    set -l tokens (commandline -opc)
    set -e tokens[1]

    for token in $tokens
        switch $token
            case '-*'
                continue
            case list show create update delete delete-all token set unset access user port host connect limits clusters echo ping
                echo $token
                return 0
        end
    end

    return 1
end

function __fish_devtunnel_using_command
    set -l command (__fish_devtunnel_root_command)
    contains -- $command $argv
end

function __fish_devtunnel_needs_command
    not __fish_devtunnel_root_command >/dev/null
end

function __fish_devtunnel_nested_command
    set -l group $argv[1]
    set -e argv[1]
    set -l saw_group 0
    set -l tokens (commandline -opc)
    set -e tokens[1]

    for token in $tokens
        switch $token
            case '-*'
                continue
        end

        if test $saw_group -eq 0
            if test "$token" = "$group"
                set saw_group 1
            end
            continue
        end

        if contains -- $token $argv
            echo $token
            return 0
        end
    end

    return 1
end

function __fish_devtunnel_needs_nested_command
    set -l group $argv[1]
    set -e argv[1]

    __fish_devtunnel_using_command $group
    and not __fish_devtunnel_nested_command $group $argv >/dev/null
end

function __fish_devtunnel_using_nested_command
    set -l group $argv[1]
    set -e argv[1]
    set -l command (__fish_devtunnel_nested_command $group $argv)

    contains -- $command $argv
end

function __fish_devtunnel_needs_echo_protocol
    __fish_devtunnel_using_command echo
    or return 1

    set -l tokens (commandline -opc)
    set -e tokens[1]
    set -l saw_echo 0
    set -l skip_next 0

    for token in $tokens
        if test $skip_next -eq 1
            set skip_next 0
            continue
        end

        if test $saw_echo -eq 0
            if test "$token" = echo
                set saw_echo 1
            end
            continue
        end

        switch $token
            case -c --certificate -pwd --password -p --port -I --interface -s --size -i --interval -t --access-token -d --description -l --labels -r --repo -e --expiration --host-header --origin-header --request-timeout --protocol --sp-tenant-id --sp-client-id --sp-secret --sp-certificate-file --sp-certificate-password --sp-certificate-store --sp-certificate-name --federated-token --mi-client-id --mi-object-id --mi-resource-id
                set skip_next 1
            case '-*'
                continue
            case http https ssh tcp udp
                return 1
        end
    end

    return 0
end

complete -c devtunnel -n __fish_devtunnel_needs_command -a list -d 'List tunnels'
complete -c devtunnel -n __fish_devtunnel_needs_command -a show -d 'Show tunnel details'
complete -c devtunnel -n __fish_devtunnel_needs_command -a create -d 'Create a tunnel'
complete -c devtunnel -n __fish_devtunnel_needs_command -a update -d 'Update tunnel properties'
complete -c devtunnel -n __fish_devtunnel_needs_command -a delete -d 'Delete a tunnel'
complete -c devtunnel -n __fish_devtunnel_needs_command -a delete-all -d 'Delete all tunnels'
complete -c devtunnel -n __fish_devtunnel_needs_command -a token -d 'Issue tunnel access token'
complete -c devtunnel -n __fish_devtunnel_needs_command -a set -d 'Set default tunnel'
complete -c devtunnel -n __fish_devtunnel_needs_command -a unset -d 'Clear default tunnel'
complete -c devtunnel -n __fish_devtunnel_needs_command -a access -d 'Manage tunnel access control entries'
complete -c devtunnel -n __fish_devtunnel_needs_command -a user -d 'Manage user credentials'
complete -c devtunnel -n __fish_devtunnel_needs_command -a port -d 'Manage tunnel ports'
complete -c devtunnel -n __fish_devtunnel_needs_command -a host -d 'Host a tunnel'
complete -c devtunnel -n __fish_devtunnel_needs_command -a connect -d 'Connect to an existing tunnel'
complete -c devtunnel -n __fish_devtunnel_needs_command -a limits -d 'List user limits'
complete -c devtunnel -n __fish_devtunnel_needs_command -a clusters -d 'List available service clusters by location'
complete -c devtunnel -n __fish_devtunnel_needs_command -a echo -d 'Run a diagnostic echo server'
complete -c devtunnel -n __fish_devtunnel_needs_command -a ping -d 'Send diagnostic messages to a remote echo server'

complete -c devtunnel -n '__fish_devtunnel_needs_nested_command access list create delete reset' -a list -d 'List access control entries'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command access list create delete reset' -a create -d 'Create an access control entry'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command access list create delete reset' -a delete -d 'Delete an access control entry'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command access list create delete reset' -a reset -d 'Reset access control entries to default'

complete -c devtunnel -n '__fish_devtunnel_needs_nested_command user login show logout' -a login -d 'Login'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command user login show logout' -a show -d 'Show logged in user'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command user login show logout' -a logout -d 'Logout'

complete -c devtunnel -n '__fish_devtunnel_needs_nested_command port list show create update delete' -a list -d 'List tunnel ports'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command port list show create update delete' -a show -d 'Show tunnel port details'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command port list show create update delete' -a create -d 'Create a tunnel port'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command port list show create update delete' -a update -d 'Update tunnel port properties'
complete -c devtunnel -n '__fish_devtunnel_needs_nested_command port list show create update delete' -a delete -d 'Delete a tunnel port'

complete -c devtunnel -s v -l verbose -d 'Enable verbose output'
complete -c devtunnel -s h -l help -d 'Show help and usage information'
complete -c devtunnel -s '?' -d 'Show help and usage information'
complete -c devtunnel -n __fish_devtunnel_needs_command -l version -d 'Show version information'

complete -c devtunnel -n '__fish_devtunnel_using_command list show create update delete delete-all token set unset limits clusters' -s j -l json -d 'Enable json output format'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access list create delete reset; or __fish_devtunnel_using_nested_command user login show logout; or __fish_devtunnel_using_nested_command port list show create update delete' -s j -l json -d 'Enable json output format'

complete -c devtunnel -n '__fish_devtunnel_using_command list' -s l -l labels -x -d 'Filter listed tunnels by any labels'
complete -c devtunnel -n '__fish_devtunnel_using_command list' -l all-labels -x -d 'Filter listed tunnels by all labels'
complete -c devtunnel -n '__fish_devtunnel_using_command list' -l limit -x -d 'Max number of tunnels returned'

complete -c devtunnel -n '__fish_devtunnel_using_command create host' -s a -l allow-anonymous -d 'Allow anonymous client access'
complete -c devtunnel -n '__fish_devtunnel_using_command create host; or __fish_devtunnel_using_nested_command access create' -s r -l repo -x -d 'Authorize connections based on repository access'
complete -c devtunnel -n '__fish_devtunnel_using_command create update host; or __fish_devtunnel_using_nested_command access create' -s e -l expiration -x -d 'Set expiration'
complete -c devtunnel -n '__fish_devtunnel_using_command create update host; or __fish_devtunnel_using_nested_command port create update' -s d -l description -x -d 'Set description'
complete -c devtunnel -n '__fish_devtunnel_using_command create host; or __fish_devtunnel_using_nested_command port create' -s l -l labels -x -d 'Set labels'
complete -c devtunnel -n '__fish_devtunnel_using_command create update host; or __fish_devtunnel_using_nested_command port create update' -l host-header -x -a unchanged -d 'Rewrite Host header'
complete -c devtunnel -n '__fish_devtunnel_using_command create update host; or __fish_devtunnel_using_nested_command port create update' -l origin-header -x -a unchanged -d 'Rewrite Origin header'
complete -c devtunnel -n '__fish_devtunnel_using_command create update; or __fish_devtunnel_using_nested_command port create update' -l request-timeout -x -d 'Timeout seconds for web requests'
complete -c devtunnel -n '__fish_devtunnel_using_command update' -l add-labels -x -d 'Add labels to tunnel'
complete -c devtunnel -n '__fish_devtunnel_using_command update' -l remove-labels -x -d 'Remove labels from tunnel'
complete -c devtunnel -n '__fish_devtunnel_using_command delete delete-all' -s f -l force -d 'Force delete'

complete -c devtunnel -n '__fish_devtunnel_using_command list show create update delete delete-all token host connect; or __fish_devtunnel_using_nested_command access list create delete reset; or __fish_devtunnel_using_nested_command port list show create update delete' -s t -l access-token -x -a '-' -d 'Authenticate with the provided token'

complete -c devtunnel -n '__fish_devtunnel_using_command token' -l scope -x -a 'create manage manage:ports host inspect connect' -d 'Access token scope'
complete -c devtunnel -n '__fish_devtunnel_using_command token' -l scopes -x -a 'create manage manage:ports host inspect connect' -d 'Access token scope'

complete -c devtunnel -n '__fish_devtunnel_using_nested_command access list create delete reset' -s p -l port-number -x -d 'Tunnel port number'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create' -s d -l deny -d 'Specify a deny rule'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create' -s a -l anonymous -d 'Allow or deny anonymous access'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create' -l tenant -d 'Allow or deny all users in the current Entra tenant'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create' -l org -x -d 'Allow or deny all members of a GitHub organization'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create' -l organization -x -d 'Allow or deny all members of a GitHub organization'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create' -l scopes -x -a 'connect manage manage:ports host inspect create' -d 'Scopes to allow or deny'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command access create delete' -s i -l index -x -d 'Access control entry index'

complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -s b -l use-browser-auth -d 'Use browser authentication'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -s d -l use-device-code-auth -d 'Use device code authentication'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -s a -l aad -d 'Login with an AAD or Microsoft account'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -s e -l entra -d 'Login with an Entra ID or Microsoft account'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -s g -l github -d 'Login with a GitHub account'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-tenant-id -x -d 'Tenant ID for service principal login'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-client-id -x -d 'Client ID for service principal login'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-secret -x -d 'Client secret for service principal login'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-certificate-file -r -F -d 'Client certificate file path'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-certificate-password -x -d 'Client certificate file password'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-certificate-store -r -F -d 'Windows Certificate store path'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l sp-certificate-name -x -d 'Client certificate subject name'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l federated-token -x -d 'Federated token for OIDC token exchange'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l mi-client-id -x -d 'Managed Identity client ID'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l mi-object-id -x -d 'Managed Identity object ID'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command user login' -l mi-resource-id -x -d 'Managed Identity resource ID'

complete -c devtunnel -n '__fish_devtunnel_using_nested_command port show create update delete; or __fish_devtunnel_using_command host' -s p -l port-number -x -d 'Local or tunnel port number'
complete -c devtunnel -n '__fish_devtunnel_using_command host' -s p -l port-numbers -x -d 'Local server port numbers'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command port create; or __fish_devtunnel_using_command host' -l protocol -x -a 'http https auto' -d 'Port protocol'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command port update' -l add-labels -x -d 'Add labels to port'
complete -c devtunnel -n '__fish_devtunnel_using_nested_command port update' -l remove-labels -x -d 'Remove labels from port'

complete -c devtunnel -n '__fish_devtunnel_using_command clusters' -l ping -d 'Measure latency to each service cluster'

complete -c devtunnel -n __fish_devtunnel_needs_echo_protocol -a http -d 'HTTP echo protocol'
complete -c devtunnel -n __fish_devtunnel_needs_echo_protocol -a https -d 'HTTPS echo protocol'
complete -c devtunnel -n __fish_devtunnel_needs_echo_protocol -a ssh -d 'SSH echo protocol'
complete -c devtunnel -n __fish_devtunnel_needs_echo_protocol -a tcp -d 'TCP echo protocol'
complete -c devtunnel -n __fish_devtunnel_needs_echo_protocol -a udp -d 'UDP echo protocol'
complete -c devtunnel -n '__fish_devtunnel_using_command echo' -s c -l certificate -r -F -d 'TLS certificate file'
complete -c devtunnel -n '__fish_devtunnel_using_command echo' -o pwd -l password -x -d 'TLS certificate password'
complete -c devtunnel -n '__fish_devtunnel_using_command echo' -s p -l port -x -d 'Local server port number'
complete -c devtunnel -n '__fish_devtunnel_using_command echo' -s I -l interface -x -d 'Local interface address'

complete -c devtunnel -n '__fish_devtunnel_using_command ping' -s s -l size -x -d 'Message size'
complete -c devtunnel -n '__fish_devtunnel_using_command ping' -s i -l interval -x -d 'Interval between messages in ms'
