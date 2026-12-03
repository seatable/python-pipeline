#!/bin/sh

if [ -f /scripts/index.py ]; then
    cd /scripts
    cat input | python index.py > output
    exit $?
else
    echo "No input file found"
    echo "Goodbye"
fi

cleanup() {
    kill -s TERM $!
    exit 0
}

trap cleanup INT TERM

while [ 1 ]; do
    sleep 60 &
    wait $!
done
