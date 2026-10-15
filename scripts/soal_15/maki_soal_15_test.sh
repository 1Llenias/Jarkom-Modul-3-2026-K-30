#!/bin/bash
for i in $(seq 1 40); do
  curl -s -H "Host: api.jujutsu.K30.com" http://192.226.4.2/lb-$i
  echo
done | grep -o '"worker":"[a-z]*"' | sort | uniq -c