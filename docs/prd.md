# Product Requirements: CPE Student Project Workflow System

Last updated: 18 Dec 2026 · Owner: Product Owner · Client: Department of Computer Engineering Administrative Staff (พี่ธุรการ)

## Product Goal

> Computer Engineering students and advisors prepare, verify, and submit senior project documents in one unified platform, enabling administrative staff to review and transfer complete project data into the faculty's E-Project system within 15 minutes per group.

## Success metrics

| Metric | Baseline (today) | Target (by Release 2) | How and when measured |
| :--- | :--- | :--- | :--- |
| Time for staff to verify and transfer data to E-Project | ~45–60 minutes per group (manual check & re-typing) | $\le$ 15 minutes per group | System timestamps & timed staff test at Release 2 review |
| Project document sets submitted complete on first try | ~35% (office estimate) | $\ge$ 80% | Count of approved vs. returned submissions in system at Release 2 review |
| Reduction in manual data entry errors into E-Project | ~20% of records require post-entry correction | $\le$ 2% | Audit comparison between system export and E-Project records at Release 2 review |
| Administrative staff satisfaction rating | — | $\ge$ 4.5 / 5 | Client feedback survey at Release 2 review |

## Epics

* **Document Preparation & Submission:** students fill project metadata and upload required PDFs · [board view](#)
* **Advisor & Staff Verification:** advisors approve and staff validate document completeness · [board view](#)
* **E-Project Data Export & Transfer:** format and export verified data for seamless E-Project entry · [board view](#)
* **Status Tracking & Notifications:** automated alerts for missing documents or revision requests · [board view](#)

## Out of scope

Direct database write-access to the faculty's legacy E-Project backend API (if restricted), thesis plagiarism checking, and course grading management.

## Links

* [Product Backlog board](#) · [Figma](#) · [Meeting notes (Notion)](#)
