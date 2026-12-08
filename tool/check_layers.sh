#!/bin/sh
# Prints files that import package:http outside the data layer.
# Empty output = layers are clean (R10).
grep -rl "package:http" lib/ | grep -v -e "core/api/" -e "_repository.dart" || true