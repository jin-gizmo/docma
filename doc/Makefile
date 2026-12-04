# Makefile to build doco.

repo_base=..

include $(repo_base)/etc/make/common.mk
include $(repo_base)/etc/make/help.mk

# ------------------------------------------------------------------------------
#+ Docma Documentation
#- While you can do make from this directory, it is recommended to do it from
#- the repo base directory.
# ------------------------------------------------------------------------------

export PYTHONPATH=$(repo_base)

USER_GUIDE=docma-user-guide

FORMATS=md site

MARKDOWN_SRC=$(shell find user-guide -name '*.md')
IMAGES=$(sort $(wildcard img/*.png) $(wildcard img/*.jpg) $(wildcard img/*.svg))
GIT_BRANCH:=$(shell git branch --show-current)

DOCS=$(patsubst %,$(dist)/doc/$(USER_GUIDE).%,$(FORMATS))
CUSTOM_DICT=$(CURDIR)/.aspell-dict


# This gets picked up in the custom mkdocs footer template
export md_footer_rhs:=v$(DOCMA_VERSION)

all:	doc

## Build the user guide.
doc:	user-guide

user-guide: DOC_TITLE=Docma User Guide
user-guide: $(DOCS)


## Remove the generated documentation.
clean:
	$(RM) -r $(dist)/doc

# Markdown as a single file.
$(dist)/doc/$(USER_GUIDE).md: $(MARKDOWN_SRC) $(IMAGES) _venv_is_on
	@mkdir -p $(dist)/doc
	md-merge --dir user-guide > $@
	cp -RL img $(dist)/doc

# Generate prepared source area for published docs
%.site: %.md $(shell find mkdocs) _venv_is_on
	@echo Generating $@
	@( \
		$(RM) -r "$@" ; \
		cp -RL mkdocs "$@" ; \
		jinja -p version="$(DOCMA_VERSION)" mkdocs/docs/index.md > "$@/docs/index.md" ; \
		md-split --config "$@/mkdocs.yml" --dir "$@/docs" $< ; \
	)

## Serve the user guide on port 8000 for local review
preview: $(dist)/doc/$(USER_GUIDE).site _venv_is_on
	mkdocs serve -f $</mkdocs.yml --open

_publish: $(dist)/doc/$(USER_GUIDE).site _venv_is_on
	mkdocs gh-deploy -f $</mkdocs.yml --clean

## Publish the user guide to GitHub pages.
ifeq ($(GIT_BRANCH),master)
publish: _publish

else
publish:
	$(error User guide must be published from "master" not "$(GIT_BRANCH)")
endif
	
## Spell check the user guide.
spell:
	@for i in $$(find user-guide -name '*.md') ; \
	do \
		echo $$i ; \
		aspell -p $(CUSTOM_DICT) check $$i ; \
	done
