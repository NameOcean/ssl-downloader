# shared by download.sh and download_multiple.sh
KEY="${NAMEOCEAN_API_KEY:-}"
if [ -z "$KEY" ] && [ -s "$DIR/API_KEY" ]; then
  KEY=$(tr -d ' \n' < "$DIR/API_KEY")
fi

# fetch URL: the zip, unpacked into $DIR. The file name comes from the URL's path, never its query:
# .../example.com.zip -> example.com.zip, .../ssl/example.com/certificate.zip -> example.com.zip
fetch() {
  local url="$1" path name zippath
  path="${url%%\?*}"
  name=$(basename "$path")
  if [ "$name" = "certificate.zip" ]; then
    name="$(basename "$(dirname "$path")").zip"
  fi
  zippath="$DIR/$name"
  if [ -n "$KEY" ]; then
    wget -q --header "Authorization: Bearer $KEY" -O "$zippath" "$url"
  else
    wget -q -O "$zippath" "$url"
  fi || { echo "ERROR: $url could not be downloaded" >&2; rm -f "$zippath"; return 1; }
  unzip -o -q "$zippath" -d "$DIR"
  if [ -d "$DIR/live" ]; then
    cp -a "$DIR/live/." "$DIR/"
    rm -rf "$DIR/live"
  fi
  rm -f "$zippath"
}
