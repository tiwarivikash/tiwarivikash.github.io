# Local preview helpers. GitHub Pages builds the live site itself on push.
#
# github-pages needs Ruby 3.3; Homebrew's default ruby (4.x) breaks it.
# Call ruby@3.3's binaries by full path: macOS's make 3.81 looks up simple
# commands on its original PATH, so exporting a new PATH is not enough.
# PATH is still exported so anything bundle starts (jekyll) finds 3.3 too.
RUBY_BIN := $(shell brew --prefix ruby@3.3 2>/dev/null)/bin
RUBY     := $(RUBY_BIN)/ruby
BUNDLE   := $(RUBY_BIN)/bundle
export PATH := $(RUBY_BIN):$(PATH)

PORT ?= 4000

.PHONY: help install serve drafts build check clean .ruby-check

help:
	@echo "make install  install gems (run once, and after Gemfile changes)"
	@echo "make serve    preview at http://localhost:$(PORT) with live reload"
	@echo "make drafts   same as serve, including _drafts/ and future-dated posts"
	@echo "make build    build the site into _site/"
	@echo "make check    build in production mode and fail on any warning or error"
	@echo "make clean    remove build output and caches"

install: .ruby-check
	$(BUNDLE) install

serve: .ruby-check
	$(BUNDLE) exec jekyll serve --livereload --port $(PORT)

drafts: .ruby-check
	$(BUNDLE) exec jekyll serve --livereload --port $(PORT) --drafts --future

build: .ruby-check
	$(BUNDLE) exec jekyll build

check: .ruby-check
	@out=$$(JEKYLL_ENV=production $(BUNDLE) exec jekyll build --strict_front_matter 2>&1); status=$$?; \
		echo "$$out"; \
		[ $$status -eq 0 ] && ! echo "$$out" | grep -qiE 'warn|error'

clean:
	rm -rf _site .jekyll-cache .jekyll-metadata .sass-cache

.ruby-check:
	@[ -x "$(RUBY)" ] && "$(RUBY)" -e 'exit(RUBY_VERSION.start_with?("3.3") ? 0 : 1)' || \
		{ echo "Need Homebrew's ruby@3.3 at $(RUBY_BIN). Install it with: brew install ruby@3.3"; exit 1; }
