#!/bin/bash

# Run some basic checks on a docma docker image

# DEBUG=1
DEBUG=

PROG=$(basename "$0")
# Arbitrary name
TEMPLATE=kito
OWNER=checkimage
DESCRIPTION=imagecheck

function debug {
	if [ "$DEBUG" != "" ]
	then
		echo "🟡 $*"
	else
		true
	fi
}
function info {
	echo "🔵 $*"
}
function ok {
	echo "🟢 $*"
}
function all_ok {
	echo "💚 $*"
}
function error {
	echo "🔴 $*"
}
function abort {
	error "$*"
	exit 1
}

# ------------------------------------------------------------------------------
[ $# -ne 1 ] && echo "Usage: $PROG docma-image" && exit 1

img="$1"

TMP=$(mktemp -d)
z=1
trap '/bin/rm -rf "$TMP"; exit $z' 0

info "Checking $img"

# ------------------------------------------------------------------------------
debug 'Checking "version" command ...'
docker run --rm "$img" version ||
	abort '"version" command failed'

# TODO: Check version
ok '"version" command ok'

# ------------------------------------------------------------------------------
# Create a new template

debug 'Checking "new" command ...'
docker run --rm -v "$TMP":/check "$img" new \
	--no-input --param description="$DESCRIPTION" \
	--param owner="$OWNER" \
	/check/$TEMPLATE ||
	abort '"new" command failed'

[ -s "$TMP/$TEMPLATE/config.yaml" ] ||
	abort '"new" command ran but missing or empty config.yaml'

ok '"new" command ok'

# ------------------------------------------------------------------------------
# Compile the template
debug 'Checking "template" command ...'
docker run --rm -v "$TMP":/check "$img" compile -i "/check/$TEMPLATE" -t "/check/${TEMPLATE}.t" ||
	abort '"compile" command failed'

[ -s "$TMP/${TEMPLATE}.t/config.yaml" ] ||
	abort '"compile" command ran but produced unexpected output'

ok '"compile" command ok'

# ------------------------------------------------------------------------------
# Render the template into HTML
debug "Checking rendering to HTML ..."
docker run --rm -v "$TMP":/check "$img" html -t "/check/${TEMPLATE}.t" -o "/check/${TEMPLATE}.html" ||
	abort '"html" command failed'

[ -s "$TMP/${TEMPLATE}.html" ] ||
	abort '"html" command ran but no output'
grep -iq '<head>' "$TMP/${TEMPLATE}.html" ||
	abort '"html" command ran but bad output (no <head>)'
grep -iq 'Welcome to Docma' "$TMP/${TEMPLATE}.html" ||
	abort '"html" command ran but bad output (bad title)'

ok '"html" command ok'


# ------------------------------------------------------------------------------
# Render the template into PDF
debug "Checking rendering to PDF ..."
docker run --rm -v "$TMP":/check "$img" pdf -t "/check/${TEMPLATE}.t" -o "/check/${TEMPLATE}.pdf" ||
	abort '"pdf" command failed'

[ -s "$TMP/${TEMPLATE}.pdf" ] ||
	abort '"pdf" command ran but no output'

head -1 "$TMP/${TEMPLATE}.pdf" | grep -q '%PDF' ||
	error '"pdf" command ran but bad output (no initial PDF marker)'
# This is a bit of a ropey check for some metadata which is easy to find
grep -aiq "^/Author ($OWNER)\$" "$TMP/${TEMPLATE}.pdf" ||
	abort '"pdf" command ran but bad output (bad author metadata)'
grep -aiq "^/Title ($DESCRIPTION)\$" "$TMP/${TEMPLATE}.pdf" ||
	abort '"pdf" command ran but bad output (bad description metadata)'
grep -aiq "^/Creator (${TEMPLATE}.*docma.*)" "$TMP/${TEMPLATE}.pdf" ||
	abort '"pdf" command ran but bad output (bad creator metadata)'

ok '"pdf" command ok'

# ------------------------------------------------------------------------------
# Get template info
debug 'Checking "info" command ...'
docker run --rm -v "$TMP":/check "$img" info -t "/check/${TEMPLATE}.t" > "$TMP/info" ||
	abort '"info" command failed'

[ -s "$TMP/info" ] ||
	abort '"info" command ran but no output'

grep -q "^description: $DESCRIPTION$" "$TMP/info" ||
	abort '"info" command ran but bad output (description)'
grep -q "^owner: $OWNER$" "$TMP/info" ||
	abort '"info" command ran but bad output (owner)'

ok '"info" command ok'


# ------------------------------------------------------------------------------
all_ok Basic checks passed

z=0
