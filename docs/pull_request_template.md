## Definition of Done Checklist
An item is Done only when every applicable box is ticked.

- [ ] **Acceptance Criteria Met:** Reviewer opens the staging link, verifies every acceptance criterion listed in the linked GitHub issue, and ticks the PR box.
- [ ] **Git Workflow & Peer Review:** No direct pushes to main are allowed, each member commits using their own GitHub account, and GitHub Branch Protection blocks merging until at least 1 teammate clicks "Approve" on the PR.
- [ ] **CI Pipeline Passes:** GitHub Actions automatically runs `npm run build`, `npm run lint`, and automated tests on every PR with 0 errors (green checkmark).
- [ ] **Automated Tests (if logic changed):** GitHub Actions runs unit/integration tests (`npm test`) for new or modified business logic (e.g., QF-AD-100-04 budget rules > 100k THB / "Other" ≤ 10%, review workflow states).
- [ ] **Deployed & Smoke-Tested:** Auto-deploys to staging on merge; QA opens staging URL and smoke-tests core flows (CMU Account sign-in, proposal drafting, review workflow, field export).
- [ ] **NFR — PDPA & Access Control (#5):** `.env` is in `.gitignore`; reviewer checks PR diff for secrets/real personal data (PDPA), verifies audit logging, and tests role access (`student`, `advisor`, `staff`) on staging.
- [ ] **NFR — Security & Performance (#3, #7):** CI dependency scan reports 0 high/critical vulnerabilities, and staging endpoints respond smoothly within the `< 2s` target.
- [ ] **Schema & API docs updated:** If database tables or API endpoints change, reviewer checks that the database schema, OpenAPI spec (`docs/api/openapi.yaml`), or architecture docs are updated in the same PR.
