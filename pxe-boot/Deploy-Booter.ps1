#Change this path to refernce your environment variables

$envfile = Join-Path $PWD.Path -ChildPath "../../plutarch-config/bootstrap/.env"

Docker compose --env-file $envfile up 