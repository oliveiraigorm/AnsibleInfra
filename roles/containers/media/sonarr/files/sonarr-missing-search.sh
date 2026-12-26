#!/bin/sh
# Asks Sonarr to search every monitored, aired episode it doesn't have yet -
# the same as Wanted -> Missing -> "Search All". Sonarr only grabs from RSS on
# its own, so anything that goes by during an indexer outage is never picked up
# without this.
#
# The API key is read from config.xml inside the container, so it never
# lands in the crontab, this script or the log.
set -eu

echo "$(date '+%F %T') starting MissingEpisodeSearch"
docker exec sonarr sh -c '
  key=$(sed -n "s:.*<ApiKey>\(.*\)</ApiKey>.*:\1:p" /config/config.xml)
  curl -fsS -X POST \
    -H "X-Api-Key: $key" -H "Content-Type: application/json" \
    -d "{\"name\":\"MissingEpisodeSearch\",\"monitored\":true}" \
    http://localhost:8989/sonarr/api/v3/command
'
echo
