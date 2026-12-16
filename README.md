# vikashtiwari.com

Source for my blog at https://vikashtiwari.com, built by GitHub Pages with Jekyll (minima theme).

## Writing a new post

Add a Markdown file to `_posts/` named `YYYY-MM-DD-title-with-dashes.md`, starting with:

```yaml
---
layout: post
title: "Post title"
date: YYYY-MM-DD 09:00:00 -0500
tags: [tag-one, tag-two]
---
```

Commit and push to `main`; the site updates within a minute or two.

## Previewing locally (optional)

Needs Homebrew's `ruby@3.3` (`brew install ruby@3.3`); the Makefile puts it on `PATH` for you.

```sh
make install   # once, and after Gemfile changes
make serve     # preview at http://localhost:4000 with live reload
make drafts    # same, including _drafts/ and future-dated posts
make check     # production build; fails on any warning or error
make clean     # remove _site/ and caches
```
