---
name: python-dev
description: The user's Python standards — comments, type annotations, imports, code organisation, cache paths and how to execute scripts. Load before writing, reviewing or running Python, alongside general-dev.
disable-model-invocation: false
---

# Python Dev

Builds on **general-dev**; load that too.

## Code Comments

Comments should be rare. Code should be self-documenting through effective naming conventions and
clean logic.

**Valid reasons for comments:**
- Justifying subtle, non-obvious or counterintuitive decisions
- Complex regex patterns (nearly impossible to read)
- Tricky algorithms with non-obvious time/space tradeoffs
- Workarounds for third-party library bugs
- Business rule constraints that aren't obvious from code

**Docstrings:** Acceptable as high-level summaries when purpose isn't clear. Prefer good typing over
explaining each input argument.

If you must add a comment, keep it very succinct. Provide only the content relevant to the reasons
above. For a comment to be more than 1 line, it must have an incredibly compelling reason in line
with those above. These are rarely justified.

## Type Annotations

- Type annotations are very important
- Prefer built-in types over `from typing ...`
- Use `|` and `None` instead of `Union`, `Optional`
- Avoid `Any` except under extreme circumstances

## Import Management

- Always import at the top of the script for base-python or installed packages
- NEVER use conditional imports with try/except to handle missing packages
- Don't deprecate code with import bypasses - if a function moves from script A to script B, update
  all references to import directly from script B instead of creating a passthrough import in script
  A

## Code Organization

- Use `_` prefix for internal attributes and methods in classes
- Don't write thin wrappers unless they save large amounts of code - call methods directly
- Favour methods and properties on a class over module-level functions — a module-level function is
  the last resort, for genuinely standalone behaviour that belongs to no owner. If a function takes
  an object as its main argument, it wants to be a method on it
- Remove deprecated code completely rather than creating compatibility layers

## File Paths

- I often use a `.cache` for local storage. When doing so, I will setup a `CACHE_DIR` or
  `get_cache_dir()`. Look for these in the `utils` or `path.py` and if they exist, use it, rather
  than manually defining it.
- It's important to use the var because you will often be working from worktrees and I want a
  centralised cache.

## Python Execution

- For stdlib-only python scripts, run python directly. Otherwise, use `uv run` for all Python script
  executions
