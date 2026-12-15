# vikashtiwari.github.io

Source for my blog at https://vikashtiwari.github.io, built by GitHub Pages with Jekyll (minima theme).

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

```sh
bundle install
bundle exec jekyll serve
```

Then open http://localhost:4000.
