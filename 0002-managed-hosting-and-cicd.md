# ADR-0002: Use Managed Cloud Hosting and GitHub Actions CI/CD with Security Scanning
Status: Proposed
Date: 2026-12-30
Deciders: Architect/tech lead, DevOps lead, QA lead
Related items: NFR #6, NFR #7

## Context
The Student E-Project system experiences peak traffic during project submission periods, where downtime directly blocks students from submitting proposals and staff from reviewing them. At the same time, the team needs a reliable way to prevent known dependency vulnerabilities from reaching releases without slowing down sprint velocity.
The forces that matter:
- NFR #6 (Availability): The system must remain reachable >= 99% of the time during the 2-week submission period (verified via uptime monitoring in Sprint 4).
- NFR #7 (Security scanning): The CI pipeline must run dependency vulnerability scans and report 0 high or critical vulnerabilities before any release tag is created (targeted for Sprint 2).
- Team skills and time: The team already uses GitHub and npm (`npm run build`, `npm test`), and needs minimal infrastructure maintenance overhead during sprints.
- Cost: Staging and initial deployment environments must fit within student/free-tier cloud budgets while remaining reliable.

## Decision
We will host the application on managed cloud platforms (with automated health checks, zero-downtime deployments, and auto-restart capabilities) paired with an external uptime monitor, and use GitHub Actions as our CI/CD pipeline with mandatory automated dependency scanning (`npm audit --audit-level=high` / GitHub Dependency Review) blocking merges and release tags if any high or critical vulnerabilities are found.

## Alternatives considered
- Self-managed VPS / bare virtual machine without managed orchestration: rejected because manual OS patching, process supervision, and SSL/reverse-proxy maintenance increase the risk of unplanned downtime during peak submission weeks (threatening NFR #6) and consume DevOps capacity.
- Manual security checks before release tags: rejected because manual dependency audits are error-prone, easily forgotten under sprint deadlines, and do not enforce NFR #7 consistently on every pull request and release tag.

## Consequences
Good: High availability (>= 99%) is supported out of the box via managed platform restarts, rolling deploys, and active uptime alerting; vulnerable dependencies are caught automatically in CI before merging or tagging a release; zero separate CI server maintenance since GitHub Actions integrates directly with the repository.
Bad / risks: Free or low-cost managed tiers may have cold-start latency or usage limits, and strict CI security gates can block urgent PRs when a transitive dependency has a newly disclosed CVE. We will mitigate this by configuring uptime monitor pings/keep-alive checks during the 2-week submission window and establishing a rapid dependency-patching workflow when CI flags an alert.
