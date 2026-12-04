
ifeq ($(repo_base),)
$(error repo_base is not set)
endif 

SHELL:=/bin/bash
dist:=$(repo_base)/dist
export PATH:=$(repo_base)/etc:$(PATH)

.DELETE_ON_ERROR:

DOCMA_VERSION:=$(shell python3 $(repo_base)/docma/version.py)
DOCMA_URL=https://github.com/jin-gizmo/docma
DOCMA_SOURCE=https://github.com/jin-gizmo/docma.git
DOCMA_DOC=https://jin-gizmo.github.io/docma

ISO_DATE=$(shell date -u +%Y-%m-%dT%H:%M:%SZ)

# ------------------------------------------------------------------------------
# Check virtual environment is not active

.PHONY: _venv_is_off _venv_is_on

_venv_is_off:
	@if [ "$$VIRTUAL_ENV" != "" ] ; \
	then \
		echo Deactivate your virtualenv for this operation ; \
		exit 1 ; \
	fi

_venv_is_on:
	@if [ "$$VIRTUAL_ENV" == "" ] ; \
	then \
		echo Activate your virtualenv for this operation ; \
		exit 1 ; \
	fi
	
