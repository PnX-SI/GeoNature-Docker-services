#!/bin/bash

cd /sources/GeoNature && uv pip install -e .

echo "Modules to install: $(ls -d /sources/gn_*/ | sort)"
for module in $(ls -d /sources/gn_*/ | sort); do
    [ -d "$module" ] && uv pip install -e "$module"
done
echo "Contribs to install: $(ls -d /sources/GeoNature/contrib/* | sort)"
for contrib in $(ls -d /sources/GeoNature/contrib/* | sort); do
    [ -d "$contrib" ] && uv pip install -e "$contrib"
done
. /entrypoint.sh