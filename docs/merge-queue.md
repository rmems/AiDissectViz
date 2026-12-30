# Qualifying the AiDissectViz merge queue

The [RM-185](https://linear.app/rpd-34/issue/RM-185) draft holds every real
PR with `number=0`. The [configuration](../.mergify.yml) uses one rule for
admission, merge, and owner queue and requeue commands. Keep the configuration
PR out of the default queue.

## Before activation

1. Qualify an owner-controlled GitHub App that checks the repository, PR
   number, head SHA and current base SHA. Verify the publisher's identity
   and who can trigger it. Replay a new push, base advance, retarget, reopened
   thread and new review request. Each must invalidate old evidence before
   merge, including when a commit is reused on another PR. Replace
   `number=0` with that app's qualified success check only in a separately
   reviewed change.
2. Confirm branch protections, the owner opt-in label `mergify-ready`, and
   Test Engine collection-only settings. Verify that automatic queueing,
   retries, quarantine and conflict resolution are off. Validate the deployed
   rule and demonstrate holds with an unqueued test PR.
3. Confirm CodeFactor analyzes `main` and PRs. Inspect security, complexity,
   duplication and ignored paths in repository settings. Generated `build/`,
   `coverage/` and `docs/build/` are already ignored by Git. Keep tracked
   source, tests, workflows, examples and fixtures in scope. Record the grade,
   the head check and any named rule change on RM-185.

## Evidence for each queue request

- Verify the PR targets current `main`, includes that base and has landed
  stack predecessors. Record both SHAs. Inspect the Julia CPU test and
  JuliaFormatter jobs, the coverage upload result, and the CodeFactor,
  Codacy and Aikido reports. Both Aikido publishers ran on
  [#49](https://github.com/rmems/AiDissectViz/pull/49/checks). A missing
  publisher holds until its applicability or replacement is verified.
- Read the full review reports. On [#52](https://github.com/rmems/AiDissectViz/pull/52/checks)
  cubic reached a review limit and Vortex reported automatic review was off.
  Kilo's successful check accompanied [two findings](https://github.com/rmems/AiDissectViz/pull/52#issuecomment-8235272789).
  Record each finding's fix or disposition and verify all requested reviewers
  and teams have finished, including reviewers who publish only comments or
  statuses. Require same-head evidence from CodeAnt, Greptile, Codex code
  and security reviews, and any requested Devin or manual review. On #52
  the [Codex summary](https://github.com/rmems/AiDissectViz/pull/52#issuecomment-8235237154)
  recorded different outcomes for code and security.
- A missing review, quota-blocked security scan, neutral or skipped required
  check, or unexpected publisher keeps the PR on hold. If Qlty is enabled,
  verify substantive analysis and formatting. Only its identified pending
  analysis-minutes usage notice is eligible for the fleet exception.
- After activation, `rmems` applies the opt-in label and explicitly requests
  `@mergifyio queue` after qualification. Dequeue, remove the label and revoke
  the attestation when evidence changes. Requeue requires fresh qualification.
