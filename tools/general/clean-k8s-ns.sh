#!/bin/bash

#!/bin/sh

# Fetch all namespaces along with their creation timestamps
kubectl get namespaces -o jsonpath='{range .items[*]}{.metadata.name} {.metadata.creationTimestamp}{"\n"}{end}' |
while read -r name creation_timestamp; do
  # Check if the namespace name contains 'unit-tests'
  case "$name" in
    *unit-tests*)
      # Convert the current time and creation timestamp to seconds since the epoch
      current_time=$(date +%s)
      creation_time=$(date -d "$creation_timestamp" +%s 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$creation_timestamp" +%s)

      # Calculate the age of the namespace in seconds
      age=$((current_time - creation_time))

      # If the namespace is at least 2 hours (7200 seconds) old, delete it
      if [ $age -ge 7200 ]; then
        echo "Deleting namespace: $name (Age: $((age / 3600)) hours)"
        kubectl delete namespace "$name"
      fi
      ;;
  esac
done
