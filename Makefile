# SPDX-License-Identifier: AGPL-3.0

#    -----------------------------------------------------
#    Copyright © 2024, 2025, 2026, 2027
#                Pellegrino Prevete
#
#    All rights reserved
#    -----------------------------------------------------
#
#    This program is free software: you can redistribute
#    it and/or modify it under the terms of the
#    GNU Affero General Public License as published by
#    the Free Software Foundation, either version 3 of
#    the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it
#    will be useful, but WITHOUT ANY WARRANTY;
#    without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#    See the GNU Affero General Public License for
#    more details.
#
#    You should have received a copy of the
#    GNU Affero General Public License
#    along with this program.
#    If not, see <https://www.gnu.org/licenses/>.

SHELL ?= bash
_VERSION ?= 0.1.1.1.1
_PROJECT=mksitemap
_DATA_TYPE ?= man
_GHPAGES_CUSTOM_DOMAIN ?= true
_DOMAIN_ROOT ?= humaninstrumentalityproject.org
_DOMAIN ?= $(_PROJECT).$(_DATA_TYPE).$(_DOMAIN_ROOT)
_DATA_DOMAIN ?= $(_PROJECT).data.$(_DOMAIN_ROOT)
_GITHUB_NS ?= themartiancompany
_GHPAGES_DOMAIN ?= $(_GITHUB_NS).github.io
_GHPAGES_HTTP_URL ?= https://$(_GHPAGES_DOMAIN)/$(_PROJECT)-$(_DATA_TYPE)
_GHPAGES_DATA_HTTP_URL ?= https://$(_GITHUB_NS).github.io/$(_PROJECT)-data
_HTTP_URL ?= https://$(_DOMAIN)
_DATA_HTTP_URL ?= https://$(_DATA_DOMAIN)
HTML_GENERATOR ?= pandoc
PREFIX ?= /usr/local
DOC_DIR=$(DESTDIR)$(PREFIX)/share/doc/$(_PROJECT)
DATA_DIR=$(DESTDIR)$(PREFIX)/share/$(_PROJECT)
MAN_DIR?=$(DESTDIR)$(PREFIX)/share/man
BUILD_DIR=build

_INSTALL_FILE=\
  install \
    -vDm644
_INSTALL_EXE=\
  install \
    -vDm755
_INSTALL_DIR=\
  install \
    -vdm755

MAN_FILES=\
  $(wildcard \
      *.1.rst)

DOCS_FILES=\
  $(wildcard \
      *.md)


all: build-man

install: install-doc install-man

prepare-man:

	_rst2man="$(
	  command \
	    -v \
	    "rst2man" || \
	  true)"; \
	if [[ "${_rst2man}" != "" ]]; then \
	  echo \
	    "The 'rst2man' program is required" \
	    "to build manuals." \
	    1>&2; \
	fi

gh-pages:

	git \
	  clone \
	    "https://github.com/$(_GITHUB_NS)/$(_PROJECT)-$(_DATA_TYPE)" \
	    --branch \
	      "gh-pages" \
	    "$(BUILD_DIR)" || \
	true; \
	git \
	  init \
	    "$(BUILD_DIR)" \
	    --initial-branch \
	      "gh-pages" \
	    --object-format="sha256" || \
	true; \
	git \
	  -C \
	    "$(BUILD_DIR)" \
	  remote \
	    add \
	      "origin-$(_GITHUB_NS)" \
	      "github:$(_GITHUB_NS)/$(_PROJECT)-$(_DATA_TYPE)" || \
	true; \
	git \
	  -C \
	    "$(BUILD_DIR)" \
	  pull \
	    "origin-$(_GITHUB_NS)" \
	      "gh-pages" || \
	true; \
	make \
	  build-man-html; \
	make \
	  build-sitemap; \
	cd \
	  "$(BUILD_DIR)"; \
	git \
	  add \
	    *"sitemap.xml" \
	    *".html"; \
	git \
 	  commit \
	    -a \
	    -S \
	    -m \
	    "Build manual pages."

build-man:

	mkdir \
	  -p \
	  "$(BUILD_DIR)"
	cp \
	  $(MAN_FILES) \
	  AUTHORS.rst \
	  "$(BUILD_DIR)"; \
	sed \
	  "s/insert.version.here/$(_VERSION)/g" \
	  "variables.rst" > \
	  "$(BUILD_DIR)/variables.rst"; \
	_HTTP_URL="$(_HTTP_URL)"; \
	_DATA_HTTP_URL="$(_DATA_HTTP_URL)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "false" ]]; then \
	  _DOMAIN="$(_GHPAGES_DOMAIN)"; \
	  _HTTP_URL="$(_GHPAGES_HTTP_URL)"; \
	  _DATA_HTTP_URL="$(_GHPAGES_DATA_HTTP_URL)"; \
	fi; \
	for _file in "$(BUILD_DIR)/"*".rst"; do \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "$${_file}"; \
	  sed \
	    "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	    -i \
	    "$${_file}"; \
	done; \
	make \
	  build-man-docutils

build-man-docutils:

	cd \
	  "$(BUILD_DIR)"; \
	echo \
	  "$${PWD}"; \
	for _file in $(MAN_FILES); do \
	  echo \
	    "Building manual for '$${_file}'."; \
	  rst2man \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}"; \
	done

build-man-pandoc:

	cd \
	  "$(BUILD_DIR)"; \
	echo \
	  "$${PWD}"; \
	for _file in $(MAN_FILES); do \
	  echo \
	    "Building manual for '$${_file}'."; \
	  pandoc \
	    --verbose \
	    -M \
	      "en" \
	    -f \
	      "rst" \
	    -t \
	      "man" \
	    -s \
	      "$${PWD}/$${_file}" \
	    -o \
	      "$${PWD}/$${_file%.rst}"; \
	done

build-man-html:

	make \
	  build-man; \
	sed \
	  "s/insert.version.here/$(_VERSION)/g" \
	  "index.variables.rst" > \
	  "$(BUILD_DIR)/index.variables.rst"; \
	cp \
	  -v \
	  "index.rst" \
	  *".html" \
	  *".css" \
	  "$(BUILD_DIR)"; \
	_HTTP_URL="$(_HTTP_URL)"; \
	_DATA_HTTP_URL="$(_DATA_HTTP_URL)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "false" ]]; then \
	  _HTTP_URL="$(_GHPAGES_HTTP_URL)"; \
	  _DATA_HTTP_URL="$(_GHPAGES_DATA_HTTP_URL)"; \
	fi; \
	for _file \
          in "$(BUILD_DIR)/favicon.html" \
             "$(BUILD_DIR)/"*"tags.html"; do \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "$${_file}"; \
	  sed \
	    "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	    -i \
	    "$${_file}"; \
	done; \
	for _file in "$(BUILD_DIR)/"*".rst"; do \
	  sed \
	    "s|insert.version.here|$(_VERSION)|g" \
	    -i \
	    "$${_file}"; \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "$${_file}"; \
	  sed \
	    "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	    -i \
	    "$${_file}"; \
	done; \
	make \
	  build-man-html-pandoc; \
	cd \
	  "$(BUILD_DIR)"; \
	rm \
	  -vrf \
	  "dark-mode.css" \
	  "favicon.html" \
	  *"tags.html" \
	  "$${PWD}/"*.1 \
	  "$${PWD}/"*".1.rst" \
	  "$${PWD}/"*".rst"

build-man-html-docutils:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(MAN_FILES); do \
	echo \
	  "Building HTML manual for '$${_file}'."; \
	  cat \
	    "$${_file%.rst}" | \
	    groff \
	      -mandoc \
	      -T \
	        "html" > \
	    "$${_file%.1.rst}.html"; \
	done; \
	echo \
	  "Building HTML manual index page."; \
	rst2html \
	  "$${PWD}/index.rst" \
	  "$${PWD}/index.html"; \

build-man-html-pandoc:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(MAN_FILES); do \
	  echo \
	    "Building HTML manual for '$${_file}'."; \
	  cat \
	    "$${PWD}/$${_file%.rst}" | \
	    groff \
	      -mandoc \
	      -T \
	        "html" > \
	    "$${PWD}/$${_file%.1.rst}.temp.html" || \
	  true; \
	  pandoc \
	    --verbose \
	    -f \
	      "html" \
	    -M \
	      "en" \
	    -H \
	      "$${PWD}/$${_file%.1.rst}.tags.html" \
	    -H \
	      "dark-mode.css" \
	    -H \
	      "favicon.html" \
	    -s \
	      "$${PWD}/$${_file%.1.rst}.temp.html" \
	    -V \
	      title="$${_file%.1.rst}" \
	    -V \
	      maxwidth="80%" \
	    -o \
	      "$${PWD}/$${_file%.1.rst}.html" || \
	  true; \
	  rm \
	    -vrf \
	    "$${PWD}/$${_file%.1.rst}.temp.html"; \
	done; \
	echo \
	  "Building HTML manual index."; \
	rst2html \
	  --initial-header-level=2 \
	  "$${PWD}/index.rst" \
	  "$${PWD}/index.temp.html"; \
	pandoc \
	  --verbose \
	  -M \
	    "en" \
	  -f \
	    "html" \
	  -H \
	    "$${PWD}/index.tags.html" \
	  -H \
	    "dark-mode.css" \
	  -H \
	    "favicon.html" \
	  -V \
	    title="" \
	  -V \
	    maxwidth="80%" \
	  -s \
	    "$${PWD}/index.temp.html" \
	  -o \
	    "$${PWD}/index.html" || \
	true; \
	echo \
	  "Building AUTHORS file HTML page."; \
	rst2html \
	  --initial-header-level=2 \
	  "$${PWD}/AUTHORS.rst" \
	  "$${PWD}/AUTHORS.temp.html"; \
	pandoc \
	  --verbose \
	  -M \
	    "en" \
	  -f \
	    "html" \
	  -H \
	    "$${PWD}/AUTHORS.tags.html" \
	  -H \
	    "dark-mode.css" \
	  -H \
	    "favicon.html" \
	  -V \
	    title="" \
	  -V \
	    maxwidth="80%" \
	  -s \
	    "$${PWD}/AUTHORS.temp.html" \
	  -o \
	    "$${PWD}/AUTHORS.html" || \
	true; \
	rm \
	  -vrf \
	  "$${PWD}/AUTHORS.temp.html" \
	  "$${PWD}/index.temp.html"

build-sitemap:

	_DOMAIN="$(_DOMAIN)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "false" ]]; then \
	  _DOMAIN="$(_GHPAGES_DOMAIN)"; \
	fi; \
	mksitemap \
	  -v \
	  --domain \
	  "$${_DOMAIN}" \
	  "$(BUILD_DIR)" \
	  "$(BUILD_DIR)/sitemap.xml"

install-doc:

	# $(INSTALL_FILE) \
	#   $(DOC_FILES) \
	#   -t \
	#   $(DOC_DIR)
	$(INSTALL_FILE) \
	  "README.md" \
	  -t \
	  $(DOC_DIR)/README.man.md

install-man:

	$(_INSTALL_DIR) \
	  "$(MAN_DIR)/man1"
	if [[ ! -e "$(BUILD_DIR)" ]]; then \
	  make \
	    build-man; \
	fi
	for _file in $(MAN_FILES); do \
          $(_INSTALL_FILE) \
	    "$(BUILD_DIR)/$${_file%.rst}" \
	    "$(MAN_DIR)/man1/$${_file%.rst}"; \
	done

publish: publish-gh-pages

publish-gh-pages:

	make \
	  "gh-pages"; \
	cd \
	  "$(BUILD_DIR)"; \
	git \
	  push \
	    "origin-$(_GITHUB_NS)" \
	    "gh-pages"

uninstall: uninstall-man

uninstall-man:

	for _file in $(MAN_FILES); do \
	  rm \
	    -vrf \
	    "$(MAN_DIR)/man1/$${_file%.rst}"; \
	done

_PHONY_TARGETS=\
  build-gh-pages \
  build-man \
  build-man-html \
  build-man-html-docutils \
  build-man-html-pandoc \
  build-man-docutils \
  build-man-pandoc \
  install \
  install-doc \
  install-man \
  prepare-man \
  publish \
  publish-gh-pages \
  uninstall \
  uninstall-man

.PHONY: $(_PHONY_TARGETS)
