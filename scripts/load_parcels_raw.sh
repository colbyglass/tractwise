#!/bin/bash
shp2pgsql -s 2264 -W UTF-8 -I -D PARCELSPRODUCT.shp scratch.parcelsproduct | psql -v ON_ERROR_STOP=1 -d nc_land