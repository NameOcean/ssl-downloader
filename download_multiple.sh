#!/bin/bash
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

for i in "$@"
do
case $i in
    -r|--reload-nginx)
    RELOAD_NGINX=true
    ;;
    *)

    ;;
esac
done

. "$DIR/lib.sh"

input="$DIR/SSL_URLS"
while IFS= read -r val
do
  [ -n "$val" ] || continue
  fetch "$val"
done < "$input"

if [ "$RELOAD_NGINX" ]; then
  if systemctl reload nginx 2>/dev/null; then
    echo "nginx reloaded via systemctl"
  elif nginx -s reload; then
    echo "nginx reloaded via nginx -s reload"
  elif supervisorctl signal HUP nginx; then
    echo "nginx reloaded via supervisorctl"
  else
    echo "ERROR: nginx reload failed, new certificates are NOT live" >&2
    exit 1
  fi
fi
