#!/usr/bin/env bash
# Tests the rules for reading a card, on this computer. Needs only a JDK.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build/test && mkdir -p build/test
javac -nowarn -d build/test \
  src/com/arcade/frontend/Catalog.java src/com/arcade/frontend/Library.java test/LibraryTest.java
java -cp build/test com.arcade.frontend.LibraryTest
