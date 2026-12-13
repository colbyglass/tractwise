#!/bin/bash
shp2pgsql -s 2264 -W UTF-8 -I -D data/raw/nash/parcels/PARCELSPRODUCT.shp scratch.parcelsproduct | psql -v ON_ERROR_STOP=1 -d tractwise