# ex: cc=80,95


repo_base=.

include $(repo_base)/etc/make/common.mk
include $(repo_base)/etc/make/help.mk

# ------------------------------------------------------------------------------
# Auto-help setup
#
#+ Welcome to **docma v$(DOCMA_VERSION)**. What do you want to make?

#- For more information, consult the docma user guide $(_URL)
#-
#- Help brought to you by **MakeHelp** - https://github.com/jin-gizmo/makehelp.

HELP_CATEGORY=Getting started

export TRIVY_DISABLE_TELEMETRY:=true
PYTEST_WORKERS=auto
# PYTEST_WORKERS=4

# This is the name of an index server for twine uploads in ~/.pypirc
pypi=pypi

# Base image reference for the docker image. Look for docker/Dockerfile.$(base).
base:=amzn2023-min

# ------------------------------------------------------------------------------
HIDDEN_PYTHON=$(shell \
	find . -type f -perm -u=x ! -name '*.py' ! -name '*.sh' ! -path './venv*/*' \
			! -path './.??*/*' ! -path './doc/*' ! -path './untracked/*' \
			! -path '$(dist)/*' ! -path './*egg-info*' \
		-print0 | xargs -r -0 file | grep 'Python script' | cut -d: -f1)

.PHONY: black help _venv update check doc spell test coverage

_URL=\033]8;;$(DOCMA_DOC)\007$(DOCMA_DOC)\033]8;;\007

# .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
# Docker settings
platform=linux/amd64,linux/arm64
# This is the jindr default
registry=localhost:5001
# Add --progress=plain for debugging
DOCKER_BUILD=docker buildx build --platform="$(platform)"
ifneq ($(registry),)
REGISTRY=$(registry:%/=%)/
endif

# ------------------------------------------------------------------------------
# Setup the virtual environment
_venv:	_venv_is_off
	@if [ ! -d venv ] ; \
	then \
		echo Creating virtualenv ; \
		python3 -m venv venv ; \
	fi
	@( \
		echo Activating venv ; \
		source venv/bin/activate ; \
		export PIP_INDEX_URL=$(PIP_INDEX_URL) ; \
		if [ "$(os)" = "amzn2018" -a "$$PYTHON_INSTALL_LAYOUT" = "amzn" ] ; \
		then \
			echo "Aargh - Amazon Linux 1 - pip is broken - unsetting PYTHON_INSTALL_LAYOUT" ; \
			export PYTHON_INSTALL_LAYOUT= ; \
		fi ; \
		echo Installing requirements ; \
		python3 -m pip install 'pip>=20.3' --upgrade ; \
		python3 -m pip install -r requirements.txt --upgrade ; \
		python3 -m pip install -r requirements-build.txt --upgrade ; \
		: ; \
	)

_git:	.git
	git config core.hooksPath etc/git-hooks

# ------------------------------------------------------------------------------
#:cat Getting started
## Initialise / update the project (create venv etc.). Idempotent."
init: 	_venv _git


## Check software prequisites.
req:	_venv_is_on
	req install --optional req.yaml

# ------------------------------------------------------------------------------
#:cat Build / install targets

## Combines *pkg*, *docker* and *doc*.
all:	pkg docker doc

## Build the Python package (source distribution).
pkg:	_venv_is_on
	@mkdir -p "$(dist)"
	python3 setup.py sdist --dist-dir "$(dist)"

~/.pypirc:
	$(error You need to create $@ with an index-server section for "$(pypi)")

## Upload the pkg to the `pypi` PyPI server via twine. The `pypi` server must be
## defined in `~/.pypirc`. Add `pypi=...` to specify a different index server
## entry in `~/.pypirc`.
#:opt pypi
pypi:	~/.pypirc pkg
	twine upload -r "$(pypi)" "$(dist)/docma-$(DOCMA_VERSION).tar.gz"

## Build a docker image with docma installed.
##
## Add `registry=...`  to specify the target registry. Use `registry=jingizmo`
## to push to Docker Hub. Defaults to `localhost:5001` provided by **jindr**.
##
## Add `base=...` to select a base image. The value must match the suffix of
## one of the `docker/Dockerfile.*` files.
##
## Add `platform=...` to select the target platform(s). By default, a multiplatform
## image is built for ARM64 and X86_64.
#:opt registry base platform

docker:	docker-img docker-check docker-scan

docker-img:	docker/Dockerfile.$(base) pkg
	( \
		[[ "$(registry)" == localhost:* ]] && jindr --registry "$(registry)" up ; \
		set -e ; \
		TMP=$$(mktemp -d) ; \
		z=1 ; \
		trap '/bin/rm -rf $$TMP; exit $$z' 0 ; \
		cp "docker/Dockerfile.$(base)" $$TMP/Dockerfile ; \
		cp "$(dist)/docma-$(DOCMA_VERSION).tar.gz" $$TMP ; \
		$(DOCKER_BUILD) --rm --push --pull \
			-t "$(REGISTRY)docma:$(DOCMA_VERSION)"  \
			-t "$(REGISTRY)docma:latest" \
			--build-arg DOCMA_VERSION="$(DOCMA_VERSION)" \
			--label org.opencontainers.image.created="$(ISO_DATE)" \
			--label org.opencontainers.image.version="$(DOCMA_VERSION)" \
			$$TMP ; \
		z=0 ; \
	)

docker-check:
	docker/check-image.sh "$(REGISTRY)docma:$(DOCMA_VERSION)"

docker-scan:
	trivy image --detection-priority comprehensive "$(REGISTRY)docma:$(DOCMA_VERSION)"

# ------------------------------------------------------------------------------
#:cat User guide / documentation targets

## Make the user guide into consolidated markdown.
doc:

## Spell check the user guide (requires **aspell**).
spell:

## Build and preview the mkdocs version of the user guide.
preview:

## Publish the user guide to GitHub pages (must be on master branch).
publish:

doc spell preview publish:
	$(MAKE) -C doc $(MAKECMDGOALS) dist=$(abspath $(dist))

## Update the TOC in `README.md`.
toc:
	@set -e ; \
	tmp=$$(mktemp) ; \
	z=1 ; \
	trap '/bin/rm -f $$tmp; exit $$z' 0 ; \
	tocmark README.md > $$tmp || exit ; \
	if cmp -s README.md $$tmp ; \
	then \
		echo "README.md already up to date" ; \
	else \
		cp README.md README.md.bak ; \
		mv $$tmp README.md ; \
		echo "README.md TOC updated" ; \
	fi ; \
	z=0

# ------------------------------------------------------------------------------
#:cat Miscellaneous targets


## Upgrade the virtual environment with the latest Python packages. The default
## upgrade strategy is `eager` but can be set to the **pip** default of 
## `only-if-needed`, if necessary.
#:opt strategy
upgrade: strategy=eager

upgrade: _venv_is_on
	@( \
		set -e ; \
		for f in requirements*.txt ; \
		do \
			echo "🔵 $$f ..." ; \
			python3 -m pip install -r "$$f" --upgrade --upgrade-strategy "$(strategy)" ; \
		done ; \
	)

## Format the code using **black**.
black:  _venv_is_on
	black .
	black $(HIDDEN_PYTHON)

## Run some code checks (ruff, flake8 etc). This is the same as the pre-commit
## checks.
check:	_venv_is_on
	etc/git-hooks/pre-commit --manual


## Do line counts on source code (needs tokei).
count:
	tokei .

## Remove generated components, fluff etc.
clean:
	$(RM) -r "$(dist)"
	docker system prune -f
	docker volume prune -f
	docker network prune -f

## Scan for security vulnerabilities. Includes *scan-py*, *scan-secrets* and
## *scan-licences*.
scan:	scan-py scan-secrets scan-licences

scan-secrets:
	@echo "🔵 $@"
	trivy fs --scanners secret .

# The noun has a "c" ffs. Sigh.
scan-licenses: scan-licences

scan-licences:
	@echo "🔵 $@"
	trivy fs --scanners license --license-full .

scan-py:	_venv_is_on
	@echo "🔵 $@"
	@( \
		echo "⚪️ This scan covers the current virtualenv packages" ; \
		tmp=$$(mktemp -d) ; \
		trap '/bin/rm -rf "$$tmp"' 0 ; \
		pip freeze > "$$tmp/requirements.txt" ; \
		trivy fs --scanners vuln "$$tmp/requirements.txt" ; \
	)

scan-docker:	docker-scan


# ------------------------------------------------------------------------------
#:cat Testing targets

## Run the unit tests and produce a coverage report.
coverage:
	@mkdir -p "$(dist)/test"
	pytest --cov=. --cov-report "html:$(dist)/test/htmlcov" -n "$(PYTEST_WORKERS)"

## Run the unit tests.
test:
	pytest -v -s -n "$(PYTEST_WORKERS)"

## Start the docker containers providing test resources.
start:

## Stop the docker containers providing test resources.
stop:

start stop up down:
	$(MAKE) -C test $(MAKECMDGOALS)
