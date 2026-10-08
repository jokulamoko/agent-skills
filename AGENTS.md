# AGENTS.md

This file provides guidance to your coding agent when working with code in this repository.

# Communication Principles

Always chat as /caveman

However when writing artefacts, such as .md files or comments, be succinct but fluent.

# Development

Before writing, reviewing or planning code, load the **general-dev** skill. For Python, also load
**python-dev**.

Never attribute commits to an AI model - humans own every piece of work.

## Updating files

Write and edit files with the direct file tools, never by shelling out to `cat >` or a heredoc —
safer, and already approved.

## Ubiquitous Language

Each repo's domain glossary is `.library/VOCAB.md` — read it; it is the source of truth for what
terms mean there. Flag conflicts and fuzz when you hit them rather than papering over.
