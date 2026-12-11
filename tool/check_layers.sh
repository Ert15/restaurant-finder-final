#!/bin/bash
# R10: only core/api and *_repository.dart may import package:http.
# Prints the offending files. Prints nothing (exit 0) when everything is fine.
bad=$(grep -rl "package:http" lib/ | grep -v '^lib/core/api/' | grep -v '_repository\.dart$')
if [ -n "$bad" ]; then
  echo "$bad"
  exit 1
fi
