#!/bin/sh
B=$(date -u +%Y%m%d%H%M%S)
sed -i "s/window.EA_BUILD='[0-9]*'/window.EA_BUILD='$B'/" index.html
echo $B > surum.txt
