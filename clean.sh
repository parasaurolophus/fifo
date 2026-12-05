#!/bin/sh

find . -name .git -prune -printf '' -o \( -name '*.exe' -type f -o \( -name compiled -o -name doc \) -type d \) -execdir rm -rf '{}' \;
