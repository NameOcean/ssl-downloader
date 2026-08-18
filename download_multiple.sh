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

input="$DIR/SSL_URLS"
while IFS= read -r val
do
  filename=$(basename "$val")
  zippath="$DIR/$filename"
  wget --no-check-certificate $val -P $DIR
  unzip -o $zippath -d $DIR
  if [ -d "$DIR/live" ]; then
      cp -a "$DIR/live/." "$DIR/"
      rm -rf "$DIR/live"
  fi
  rm $zippath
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
