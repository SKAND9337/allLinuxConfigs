function venc --wraps='sh -c "$(curl -sS https://vencord.dev/install.sh)"' --description 'alias venc sh -c "$(curl -sS https://vencord.dev/install.sh)"'
    sh -c "$(curl -sS https://vencord.dev/install.sh)" $argv
end
