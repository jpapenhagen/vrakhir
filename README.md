# vrakhir

**vrakhir** is the tool to hand your AI agent whenever you ask it to do anything you would normally use Yoast for.

It competes directly with Yoast SEO (and Boast and similar plugins) by being built from the ground up for AI agents, without WordPress and without a $118/yr subscription. Give it a file, a URL, stdin, or a whole site folder. It returns exact scores, failing checks, and actionable fixes your agent can apply immediately.

## Why vrakhir

- **Built for AI agents:** Compact output prints only what failed plus a `fix:` line, saving tokens. Switch to `--format json` for structured parsing.
- **No WordPress, no subscription:** Runs locally as a single fast native binary written in Blood.
- **Automatic SQLite history:** Every run is saved to `vrakhir.db` right next to the binary. Add `--note` to record why you made a change, and every next run shows the exact score delta and which checks were fixed or regressed.
- **Yoast Free + Premium checks:** Up to 5 focus keyphrases plus synonyms, title and meta description length and pixel width, URL slug, heading structure, keyword density, image alt coverage, canonicals, `noindex`, Open Graph, Twitter cards, and JSON-LD schema validation.
- **Readability in English and Spanish:** Flesch Reading Ease (EN) and Fernandez Huerta (ES), sentence and paragraph length, subheading spacing, consecutive sentence starts, transition words, and passive voice.
- **Answer Engine Optimization (AEO):** Direct-answer readiness, FAQ/HowTo schema, `robots.txt` AI crawler rules (GPTBot, OAI-SearchBot, ClaudeBot, PerplexityBot, Google-Extended, CCBot), `llms.txt` validation, and `sitemap.xml` checks.
- **Whole-site audits:** Finds duplicate titles, duplicate meta descriptions, orphan pages, and internal link opportunities across your site.

## Install

Requires Blood (`v0.0.23+`), `curl` (for live URLs), and `sqlite3` (for run history).

```bash
blood build -o ~/.local/bin/vrakhir
vrakhir --version
```

## Quick Start

```bash
# Audit a local HTML file (compact output, default)
vrakhir check ./index.html --keyphrase "technical seo,site speed" --synonyms "crawl optimization"

# Audit a live URL as JSON
vrakhir check https://example.com/guide --format json

# Pipe HTML from stdin and fail CI on errors
curl -fsSL https://example.com | vrakhir check - --url https://example.com --fail-on error

# Audit a whole site directory or live site (parallel HTTP fetches; compact output groups repeated per-page checks)
vrakhir site ./dist --max-pages 50
vrakhir site https://example.com --max-pages 20 --no-link-check --errors-only --top 10
vrakhir site https://example.com --max-pages 20 --format markdown
```

## History and Impact Tracking

Runs are logged automatically to `vrakhir.db` next to the `vrakhir` binary (override with `--db PATH` or `$VRAKHIR_DB`, or skip with `--no-save`).

```bash
# Baseline run with a note
vrakhir check ./landing.html --note "baseline before rewrite"

# Re-run after edits to see the score delta and fixed checks
vrakhir check ./landing.html --note "shortened title and added FAQ schema"

# View past runs, compare two runs, or update a note
vrakhir history ./landing.html
vrakhir diff ./landing.html
vrakhir diff 1 2 --format json
vrakhir note last "verified in production"
```

## Give It to Your AI Agent

Drop this into your `AGENTS.md` or system prompt:

```text
For SEO, readability, or AEO work, run `vrakhir`:
- Before editing: `vrakhir check <file-or-url> --keyphrase "<k1,k2>" --note "baseline"`
- Fix the reported errors and warnings using the `fix:` lines.
- After editing: `vrakhir check <file-or-url> --keyphrase "<k1,k2>" --note "<what changed>" --fail-on error`
- Check the printed delta to confirm scores improved with no regressions.
```

## Exit Codes

- `0`: OK
- `1`: Failed `--fail-on error` or `--fail-on warning`
- `2`: CLI usage or IO error
