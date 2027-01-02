# ADR-0001: Sign in with CMU Account and keep roles in our own database

Status: Proposed
Date: 2026-12-22
Deciders: whole team (ADR owner: tech lead)
Related items: #14, #8, #17, #18, nfr #5

## Context

- The client asked for sign-in with CMU Account (meeting on 15 Dec 2026).
- The system has three roles with different rights: student, advisor and staff (#14).
- Proposals contain names, student IDs and budget data. Only the project owner, the assigned advisor and staff may open one, and every view must be logged (nfr #5).
- We have not yet tested whether our app can use CMU Account, or whether it tells us a user's role (#8).

## Decision

We will use CMU Account (OAuth) to confirm who a user is, and store each user's role (student, advisor or staff) in our own database. The back-end API will check the user's role and their link to the proposal before it returns any data.

## Alternatives considered

- Our own username and password: rejected because we would have to store and protect passwords and handle resets, users would need one more account, and the client asked for CMU Account.
- CMU Account for both sign-in and roles: rejected because we do not know yet that it returns a role (#8), and it cannot tell us which advisor is assigned to which proposal, so we need that data in our database anyway.

## Consequences

Good:
- We store no passwords, and users sign in with an account they already have.
- Access rules are in one place, so we can test them for all three roles (nfr #5).

Bad / risks:
- CMU may refuse our app or not return the data we need. We will finish spike #8 in Sprint 1, and the PO will choose a fallback if it fails.
- Nobody can sign in while CMU Account is down.
- Someone has to assign and update roles. Who does this is still to be agreed.
