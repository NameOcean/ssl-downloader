#!/bin/bash
# ./download.sh URL : one certificate zip into this folder (<domain>/fullchain.pem, privkey.pem, ...).
# The zips are private: NameOcean's own servers are known by their address; anyone else sends an
# API key with ssl:read, from NAMEOCEAN_API_KEY or the file API_KEY next to this script.
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
. "$DIR/lib.sh"
fetch "$1"
