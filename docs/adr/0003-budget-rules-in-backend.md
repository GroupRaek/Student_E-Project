# ADR-0003: Check budget rules in the backend, with rates stored in the database
Status: Accepted
Date: 2026-12-28
Deciders: Frontend developer, Backend developer
Related items: #9, #15, #16, NFR #3, NFR #4

## Context
Budget is the section staff return most often. Form QF-AD-100-04 limits
unit rates, asks for a reason when an item is over 100,000 THB, and caps
"Other" at 10%. Faculty rates may change, and the current rates are not
confirmed yet (#9). In Release 2, staff should be able to edit budget
rules without code changes. Students need clear errors before they submit.

## Decision
We will check all budget rules in the backend API and store unit-rate
limits in the `budget_rates` table with effective dates. The web app may
show quick hints, but the backend result decides if a budget can be submitted.

## Alternatives considered
- Rules in the web app only: rejected because requests can bypass the web
  app, so wrong budgets could still reach staff.
- Rates hardcoded in the backend: rejected because every rate change would
  need a developer to edit and redeploy the code.

## Consequences
Good: every budget is checked by the same rules before staff see it, and
rates can change without a code change.
Bad / risks:
- Checks need a server call. We will show quick hints in the web app and
  test response time against NFR #3.
- Missing or wrong rates give wrong results. We will confirm rates with
  staff (#9) and store the source document of each rate.
- Only unit rates can change without a code change. The 100,000 THB and
  10% limits are still fixed, so letting staff edit them in Release 2
  needs extra design.
