# Loop Prompt Optimizer — worked examples

Before/after rewrites showing the conversion in practice. The SKILL.md body has one standard-mode example; these add a second standard case and a full **Codex 4K** case.

---

## Example A — standard mode (a one-shot draft that *shouldn't* become a loop)

Not every prompt deserves a loop. Recognizing that is part of the job.

**Draft in:** *"Rename the `usr` parameter to `user` everywhere in `auth/`."*

**Rewritten out:**

> This is a single, deterministic edit with a built-in check — it doesn't need a loop, just a clear done-condition. Lightly tightened:
>
> ```
> /goal Every `usr` parameter in `auth/` is renamed to `user`, with nothing else changed.
>
> Done when: `grep -rn '\busr\b' auth/` returns no parameter references, the package
> builds, and the diff touches only renames (no logic changes).
> ```

**What changed:** added an observable done-condition and a verification command, but deliberately *did not* wrap it in act/verify/diagnose scaffolding — the task is single-shot. Forcing a full loop here would be noise.

---

## Example B — standard mode (open-ended → bounded loop)

**Draft in:** *"Get our Lighthouse performance score up on the marketing site. It's pretty slow right now, especially on mobile."*

**Rewritten out:**

```
/goal Mobile Lighthouse performance for the marketing site is ≥ 90 on the home, pricing, and blog-index pages.

Success criteria — DONE only when all of these are objectively true:
- `lighthouse <url> --preset=perf --form-factor=mobile` reports Performance ≥ 90 for all three pages.
- No page's content or functionality regressed (links, forms, and above-the-fold copy unchanged).
- Each change has a one-line rationale tied to a Lighthouse opportunity (LCP, CLS, unused JS, etc.).

Stop conditions:
- SUCCESS: all three pages ≥ 90 → report the score deltas and what drove each.
- BLOCKED: after 6 non-progressing changes, or if the ceiling is a third-party script you
  can't change → stop and report the current scores, the limiting factor, and options.

## Context
- Static marketing site; pages under `src/pages/{index,pricing,blog}`.
- Run Lighthouse locally against a production build (`npm run build && npm run preview`).
- Current mobile scores hover in the 60s; LCP and unused JavaScript are the loudest warnings.

## Loop
Repeat until a stop condition is hit:
1. Act — pick the largest current Lighthouse opportunity and address it (defer/split JS,
   right-size images, preload the LCP asset, etc.).
2. Verify — rebuild and re-run Lighthouse mobile on all three pages; record the new scores.
3. If any page is still < 90 — diagnose the top remaining opportunity, switch tactic if the
   last change didn't move the needle, and note what you tried.

## Report
On SUCCESS: before/after scores per page and the change behind each gain.
On BLOCKED: current scores, the limiting factor, and the trade-offs to lift it further.
```

**What changed:** "pretty slow" became a numeric, per-page target with a tool to verify it; added a regression guard so the loop can't win by deleting content; bounded the effort at 6 changes. *Assumption:* ≥ 90 on three representative pages stands in for "the site" — widen the page list if needed.

---

## Example C — Codex mode (4,000-character cap)

The same rigor, compressed to fit Codex. Prose becomes terse imperatives; the `/goal`, criteria, stop conditions, and loop survive intact.

**Draft in (target: codex):** *"I want Codex to add pagination to our `/api/orders` endpoint. Right now it returns every order in one giant JSON array which is timing out for big accounts. We use Express and Postgres. It should be backward compatible if possible and obviously needs tests. Make sure it's well documented too and follows our existing code style."*

**Rewritten out** (verified at **1,472** characters — well under 4,000):

```
/goal GET /api/orders is paginated (limit/offset), backward compatible, tested, and documented.

Success criteria — DONE only when all are true:
- GET /api/orders?limit=L&offset=O returns at most L orders from offset O, plus a total count.
- No params -> same shape as today (default limit, offset 0); existing callers don't break.
- Query uses SQL LIMIT/OFFSET (not in-memory slicing); large accounts no longer time out.
- New tests cover: default call, limit, offset, last page, empty page. All tests pass.
- The route's doc comment / API doc states the params, defaults, and response shape.

Stop conditions:
- SUCCESS: all criteria verified -> report the changes and test results.
- BLOCKED: after 4 non-progressing attempts, or if pagination breaks an existing
  contract you can't preserve -> stop and report the conflict and options.

## Context
- Express + Postgres. Endpoint currently returns all orders as one JSON array.
- Match existing route/test style; reuse the current DB query layer.

## Loop
Repeat until a stop condition is hit:
1. Act — add limit/offset params (validate; sane defaults) and push them into the SQL query.
2. Verify — run the tests above and a no-params call; confirm shape is unchanged and paging works.
3. If any check fails — diagnose, adjust, and note it so you don't repeat the attempt.

## Report
SUCCESS: files changed, the query, and test output.
BLOCKED: the failing check, what you tried, and the closest working state.
```

**What changed:** dropped restated background ("giant JSON array", framework names appear once in Context), turned "backward compatible if possible" into a hard criterion plus a BLOCKED branch for when it can't hold, and made "well documented" / "tests" verifiable. **Final count: 1,472 / 4,000** via `scripts/count_chars.sh`.
