#!/bin/sh
# run pmbootstrap in a privileged container (image pmb-env, see Dockerfile);
# the work dir persists in ./work, the mainline kernel tree is mounted for
# "pmbootstrap build --src"
H=/home/tot/work/pmos-dream2lte
K=/home/tot/work/mainline-dream2lte
exec docker run --rm -i --privileged -v /dev:/dev -v $H:$H -v $K:$K:ro \
	-v $H/cfg:/home/tot/.config -v /home/tot/.ssh:/home/tot/.ssh:ro \
	-v /etc/localtime:/etc/localtime:ro -w $H pmb-env \
	python3 $H/src/pmbootstrap/pmbootstrap.py -w $H/work "$@"
