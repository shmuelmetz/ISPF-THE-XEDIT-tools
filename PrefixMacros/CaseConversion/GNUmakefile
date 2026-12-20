# GNUmakefile -- CaseConversion: case and identifier format commands for THE
# and XEDIT
#
# The THE and XEDIT macros are the same Rexx files under the names each
# editor looks for: src/<name>.rex is copied to build/the/<name>.the and
# build/xedit/<NAME>.XEDIT (committed: the product). The ISPF macros in
# ispf/ are separate TSO/E REXX.
#
#   build   copy src/ to build/
#   check   fail if build/ differs from src/
#   release zip the THE, XEDIT and ISPF macros, README.md and the license
#           into out/CaseConversion-<version>.zip (version from the newest
#           CaseConversion-* tag, else the commit)
#
# Written by Claude (Opus 5.5), 6 Dec 2026, for Seymour J. Metz (Shmuel).

NAMES := casecnv cml snk snt ttl idfmt camel snake
THE   := $(foreach n,$(NAMES),build/the/$(n).the)
XEDIT := $(foreach n,$(NAMES),build/xedit/$(shell echo $(n) | tr a-z A-Z).XEDIT)

ISPF  := $(foreach n,$(NAMES),ispf/$(shell echo $(n) | tr a-z A-Z).rexx)
VERSION := $(patsubst CaseConversion-%,%,$(shell git describe --tags --match 'CaseConversion-*' --always 2>/dev/null))

.PHONY: build check release
build: $(THE) $(XEDIT)

build/the/%.the: src/%.rex
	@mkdir -p build/the
	cp $< $@

build/xedit/CASECNV.XEDIT: src/casecnv.rex
build/xedit/CML.XEDIT: src/cml.rex
build/xedit/SNK.XEDIT: src/snk.rex
build/xedit/SNT.XEDIT: src/snt.rex
build/xedit/TTL.XEDIT: src/ttl.rex
build/xedit/IDFMT.XEDIT: src/idfmt.rex
build/xedit/CAMEL.XEDIT: src/camel.rex
build/xedit/SNAKE.XEDIT: src/snake.rex
$(XEDIT):
	@mkdir -p build/xedit
	cp $< $@

check:
	@status=0; \
	for n in $(NAMES); do \
	    u=`echo $$n | tr a-z A-Z`; \
	    cmp -s src/$$n.rex build/the/$$n.the || { echo "OUT OF DATE: build/the/$$n.the"; status=1; }; \
	    cmp -s src/$$n.rex build/xedit/$$u.XEDIT || { echo "OUT OF DATE: build/xedit/$$u.XEDIT"; status=1; }; \
	done; \
	if [ $$status = 0 ]; then echo "build/ matches src/"; fi; exit $$status

# Each editor's macros in their own folder of the zip: the/, xedit/, ispf/.
release: check
	@mkdir -p out
	$(RM) out/CaseConversion-$(VERSION).zip
	cd build && zip -q ../out/CaseConversion-$(VERSION).zip $(patsubst build/%,%,$(THE) $(XEDIT))
	zip -q out/CaseConversion-$(VERSION).zip $(ISPF) README.md
	zip -j -q out/CaseConversion-$(VERSION).zip ../../LICENSE
	@echo "wrote out/CaseConversion-$(VERSION).zip"
