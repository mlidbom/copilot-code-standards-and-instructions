#!/bin/sh
# Does nothing, since 2026-12-27. The skills that were here are in Cloyt's libraries, which give them to each aigent, and
# no checkout has this catalog attached any more.
#
# It stays because a checkout of an older commit still has the hook that runs this file at the start of an hsession, and
# that hook clones the catalog when it doesn't find the file.
exit 0
