#!/bin/sh
# Symlink this repo's packages into the pmaports clone (src/pmaports), where
# pmbootstrap looks for them. pmb.sh mounts the workspace at the same path
# inside the container, so the links resolve there too.
set -e
H=$(cd "$(dirname "$0")/.." && pwd)
cd "$H/pmaports"
find . -name APKBUILD | while read -r a; do
	d=${a%/APKBUILD}; d=${d#./}
	t=$H/src/pmaports/$d
	if [ -e "$t" ] && [ ! -L "$t" ]; then
		echo "$t exists and is not a link, left alone" >&2
		continue
	fi
	ln -sfn "$H/pmaports/$d" "$t"
	echo "linked $d"
done
