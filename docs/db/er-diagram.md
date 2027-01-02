# Database design (Release 1, second draft)

- For **MySQL 8.0.16 or newer**.
- This picture matches [`schema.sql`](schema.sql). If you change one, change the other.
- An **ER diagram** shows the tables and how they link to each other.
- It follows sections 1-11 of form **QF-AD-100-04** (issued 4 Nov 2568).
- [`form-data.sql`](form-data.sql) adds the choices printed on the form: 6 spending types and 10 strategies. Run it after `schema.sql`.
- **Not included:**
  - the grey parts of the form, filled in after the project (actual results, evaluation, PR/PO, actual spending, sections 12-13)
  - booking a room or building. Places are only text
  - email notifications (Release 2)
- **E-Project is the faculty's separate system.** After staff approve, they copy the data into it by hand. In Release 1, our system does not send anything to it.

## Overview

A proposal is in the middle. Everything a student fills in belongs to it.

```mermaid
erDiagram
    proposals ||--o{ proposal_strategies : "sections 4, 5"
    proposals ||--o{ activities : "section 1"
    proposals ||--o{ participant_groups : "section 7"
    proposals ||--o{ income_sources : "section 10"
    proposals ||--o{ budget_items : "section 10"
    activities ||--o{ activity_plan_steps : "section 6"
    activities ||--o{ activity_places : "section 8"
    activities ||--o{ activity_indicators : "section 9"
    activities |o--o{ budget_items : "costs"
    proposals ||--o{ proposal_members : "has"
    proposals ||--o{ attachments : "has"
    proposals ||--o{ reviews : "receives"
```

- Sections 2, 3 and 11 have only one answer, so they are columns in `proposals`, not tables.
- Not in this small picture: `users`, `audit_logs`, and the lists of choices (`strategies`, `budget_categories`, `budget_rates`).

## Full diagram

```mermaid
erDiagram
    users |o--o{ proposals : "advises"
    users ||--o{ proposal_members : "joins as"
    proposals ||--o{ proposal_members : "has"
    proposals ||--o{ proposal_strategies : "supports"
    strategies ||--o{ proposal_strategies : "is chosen in"
    proposals ||--o{ activities : "has"
    activities ||--o{ activity_plan_steps : "is planned in"
    activities ||--o{ activity_places : "happens at"
    activities ||--o{ activity_indicators : "is measured by"
    proposals ||--o{ participant_groups : "is for"
    proposals ||--o{ income_sources : "gets money from"
    activities |o--o{ budget_items : "costs"
    proposals ||--o{ attachments : "has"
    users ||--o{ attachments : "uploads"
    budget_categories ||--o{ budget_rates : "has limits"
    proposals ||--o{ budget_items : "has"
    budget_categories |o--o{ budget_items : "groups"
    budget_rates |o--o{ budget_items : "limits"
    proposals ||--o{ reviews : "receives"
    users ||--o{ reviews : "writes"
    users |o--o{ audit_logs : "is recorded in"

    users {
        bigint id PK
        varchar cmu_account UK
        varchar full_name
        varchar student_id UK
        enum role "student, advisor, staff"
        boolean is_active
        datetime created_at
    }
    proposals {
        bigint id PK
        varchar title "S1"
        enum project_type "S1: routine, strategic, special"
        varchar coordinating_unit "S2"
        varchar responsible_unit "S2"
        varchar joint_units "S2"
        varchar kpi_owner "S2"
        text description "S3"
        text expected_results "S11"
        date start_date
        date end_date
        bigint advisor_id FK
        enum status
        datetime submitted_at
        datetime created_at
        datetime updated_at
    }
    proposal_members {
        bigint proposal_id PK, FK
        bigint user_id PK, FK
        enum member_role "leader, member"
        tinyint leader_slot "calculated, allows max one leader"
        datetime added_at
    }
    strategies {
        bigint id PK
        enum level "cmu (S4), faculty (S5)"
        int number
        varchar name
        boolean is_other
        boolean is_active
    }
    proposal_strategies {
        bigint proposal_id PK, FK
        bigint strategy_id PK, FK
        varchar other_text "only for other"
        int priority "faculty only"
        decimal percentage "faculty only"
    }
    activities {
        bigint id PK
        bigint proposal_id FK
        int position "1, 2, 3..."
        varchar name "S1"
    }
    activity_plan_steps {
        bigint id PK
        bigint activity_id FK
        enum phase "S6: before, during, after"
        varchar details
        date start_date
        date end_date
        varchar note
    }
    activity_places {
        bigint id PK
        bigint activity_id FK
        varchar name "S8"
        varchar location "S8"
    }
    activity_indicators {
        bigint id PK
        bigint activity_id FK
        enum indicator_type "S9: faculty, other"
        varchar name
        varchar target_value
    }
    participant_groups {
        bigint id PK
        bigint proposal_id FK
        enum group_type "S7: target, related"
        varchar description
        int people_count
    }
    attachments {
        bigint id PK
        bigint proposal_id FK
        bigint uploaded_by FK
        varchar document_type
        varchar file_name
        varchar storage_key UK
        varchar mime_type
        bigint size_bytes
        datetime uploaded_at
    }
    budget_categories {
        bigint id PK
        varchar name UK
        boolean is_other
        tinyint other_slot UK "calculated, allows max one Other"
        boolean is_active
    }
    budget_rates {
        bigint id PK
        bigint category_id FK
        varchar rate_name
        varchar unit
        varchar unit_2 "empty = not needed"
        decimal max_unit_rate
        date effective_from
        date effective_to
        varchar source_document
    }
    income_sources {
        bigint id PK
        bigint proposal_id FK
        enum source_type "S10: faculty_income, government, other"
        varchar plan_name
        varchar work_name
        varchar money_category
        varchar project_code
        varchar other_text "only for other"
        decimal amount
    }
    budget_items {
        bigint id PK
        bigint proposal_id FK
        bigint activity_id FK
        bigint category_id FK
        bigint budget_rate_id FK
        boolean no_rate_applies "TRUE = no limit fits"
        varchar description "S10"
        decimal quantity
        varchar unit
        decimal quantity_2 "if the sum has 3 numbers"
        varchar unit_2
        decimal unit_rate
        varchar budget_code
        varchar special_approval_reason
        decimal line_total "calculated"
        boolean requires_special_approval "calculated"
    }
    reviews {
        bigint id PK
        bigint proposal_id FK
        bigint reviewer_id FK
        enum decision "acknowledged, approved, rejected"
        text reason "needed if rejected, optional comment if acknowledged"
        datetime created_at
    }
    audit_logs {
        bigint id PK
        bigint user_id FK
        varchar attempted_account
        varchar action
        enum outcome "allowed, denied"
        bigint proposal_id "not a link, see below"
        enum old_status
        enum new_status
        datetime created_at
    }
```

**How to read it**

- `S6` = section 6 of the form.
- `PK` = the row's unique ID. `FK` = a link to another table. `UK` = no two rows can have the same value.
- `||--o{` = one row links to zero or many. `|o--o{` = the same, but the link can be empty.
- `enum` = only the listed values are allowed. "Calculated" = the database fills it in, so the backend must not.
- `budget_items` links to `activities` with two columns together (`proposal_id` + `activity_id`). So a line can never point to an activity of another proposal.
- `audit_logs.proposal_id` has no line on purpose. We must be able to log attempts to open a proposal that does not exist, and keep the log after a draft is deleted.

## Tables

| Table | What it is for |
|---|---|
| `users` | People allowed in, and their role. No passwords. |
| `proposals` | One row per project proposal, with its current status and the form fields that have one answer. |
| `proposal_members` | Which students are in which proposal, and who leads it. |
| `strategies` | The strategies printed on the form. Fixed choices. |
| `proposal_strategies` | Which strategies a proposal chose. Faculty ones have an order and a percentage. |
| `activities` | The activities of a project. A project without sub-activities has one: the project itself (ASSUMPTION). |
| `activity_plan_steps` | The work plan: what happens before, during and after, with dates. |
| `activity_places` | Where an activity happens. Text only, not a booking. |
| `activity_indicators` | How success is measured, and the target. |
| `participant_groups` | Who the project is for and who else is involved, with numbers. |
| `attachments` | Details of each uploaded file and where it is stored, not the file itself. |
| `budget_categories` | The 6 types of spending on the form, including "Other". |
| `budget_rates` | Announced price limits, their dates and the official source. |
| `income_sources` | Where the money comes from. |
| `budget_items` | The lines of a proposal's spending table. |
| `reviews` | History of advisor and staff decisions. |
| `audit_logs` | Who did what and when, including denied attempts. |

**Why so many tables?** A project can have many activities, and each activity many steps, places and indicators. One table can only keep a list by adding rows, so each list needs its own table.

## Where each form field is saved

The API names are in [`openapi.yaml`](../api/openapi.yaml). `[]` = a list.

| Form section | Form field | Table.column | API field |
|---|---|---|---|
| 1 | ชื่อโครงการหลัก | `proposals.title` | `title` |
| 1 | กิจกรรมย่อย (ถ้ามี) | `activities.name` | activities `items[].name` |
| 1 | ประเภทโครงการ | `proposals.project_type` | `projectType` |
| 2 | หน่วยงานประสานและกำกับ | `proposals.coordinating_unit` | `coordinatingUnit` |
| 2 | หน่วยงานรับผิดชอบหลัก | `proposals.responsible_unit` | `responsibleUnit` |
| 2 | หน่วยงานร่วมรับผิดชอบ | `proposals.joint_units` | `jointUnits` |
| 2 | ผู้กำกับดูแลตัวชี้วัด (KPI OWNER) | `proposals.kpi_owner` | `kpiOwner` |
| 3 | หลักการและเหตุผล | `proposals.description` | `description` |
| 4 | ยุทธศาสตร์มหาวิทยาลัย | `proposal_strategies.strategy_id` | strategies `cmu[].strategyId` |
| 4 | อื่นๆ (โปรดระบุ) | `proposal_strategies.other_text` | strategies `cmu[].otherText` |
| 5 | ยุทธศาสตร์ของคณะ | `proposal_strategies.strategy_id` | strategies `faculty[].strategyId` |
| 5 | เรียงลำดับความสำคัญ | `proposal_strategies.priority` | the order of `faculty[]` |
| 5 | เปอร์เซ็นต์ความสอดคล้อง | `proposal_strategies.percentage` | strategies `faculty[].percentage` |
| 6 | แผนก่อน / จัด / สรุป | `activity_plan_steps.phase` | activities `items[].planSteps[].phase` |
| 6 | การดำเนินงาน | `activity_plan_steps.details` | activities `items[].planSteps[].details` |
| 6 | ระยะเวลาดำเนินงาน | `activity_plan_steps.start_date`, `end_date` | activities `items[].planSteps[].startDate`, `endDate` |
| 6 | หมายเหตุ | `activity_plan_steps.note` | activities `items[].planSteps[].note` |
| 7.1, 7.2 | กลุ่มเป้าหมาย, ผู้ที่เกี่ยวข้อง | `participant_groups.group_type`, `description` | participants `items[].groupType`, `description` |
| 7.1, 7.2 | จำนวน (คน) | `participant_groups.people_count` | participants `items[].peopleCount` |
| 8 | ชื่อสถานที่, ตำแหน่งที่ตั้ง | `activity_places.name`, `location` | activities `items[].places[].name`, `location` |
| 9 | กำหนดโดยคณะ / อื่นๆ | `activity_indicators.indicator_type` | activities `items[].indicators[].indicatorType` |
| 9 | ตัวชี้วัด, ค่าเป้าหมาย | `activity_indicators.name`, `target_value` | activities `items[].indicators[].name`, `targetValue` |
| 10 | เงินรายได้ / เงินแผ่นดิน / อื่นๆ | `income_sources.source_type` | budget `income[].sourceType` |
| 10 | แผนงาน, งาน/กิจกรรม, หมวดเงิน, รหัสโครงการ | `income_sources.plan_name`, `work_name`, `money_category`, `project_code` | budget `income[].planName`, `workName`, `moneyCategory`, `projectCode` |
| 10 | อื่นๆ (โปรดระบุ) | `income_sources.other_text` | budget `income[].otherText` |
| 10 | วงเงิน (บาท) | `income_sources.amount` | budget `income[].amount` |
| 10 | กิจกรรม... | `budget_items.activity_id` | budget `items[].activityId` |
| 10 | The 6 types (ค่าตอบแทน ... อื่นๆ) | `budget_items.category_id` | budget `items[].categoryId` |
| 10 | รายการ | `budget_items.description` | budget `items[].description` |
| 10 | จำนวน x จำนวน x บาท | `budget_items.quantity`, `unit`, `quantity_2`, `unit_2`, `unit_rate` | budget `items[].quantity`, `unit`, `quantity2`, `unit2`, `unitRate` |
| 10 | ราคารวม (not over / over 100,000) | `budget_items.line_total`, `requires_special_approval` | budget `items[].lineTotal`, `requiresSpecialApproval` |
| 10 | * ระบุเหตุผลความจำเป็น | `budget_items.special_approval_reason` | budget `items[].specialApprovalReason` |
| 10 | รหัสงบประมาณ | `budget_items.budget_code` | budget `items[].budgetCode` |
| 10 | The totals (รวม) | Not saved, calculated each time | budget `incomeTotal`, `activityTotals[]`, `total` |
| 11 | ผลที่คาดว่าจะได้รับ | `proposals.expected_results` | `expectedResults` |

**Ours, not on the form:** `budget_items.no_rate_applies` ("no limit applies"), advisor, members, attachments, and `proposals.start_date` / `end_date` (the form's dates are in the work plan).

## How a budget line is calculated

| Example | quantity, unit | quantity_2, unit_2 | unit_rate | line_total |
|---|---|---|---|---|
| Food: people x meals x baht | 50 คน | 2 มื้อ | 120 | 12,000 |
| Souvenir: pieces x baht | 2 ชิ้น | empty | 500 | 1,000 |
| Materials: only one amount | 1 งาน | empty | 3,500 | 3,500 |

- The database calculates `line_total`. The backend adds up the totals.
- Over 100,000 THB: the line is flagged, and a reason is needed before submitting. It does not block. Exactly 100,000 is not flagged.

## Statuses

| Status | Meaning | Next step |
|---|---|---|
| `draft` | Student is still writing | Student submits → `submitted` |
| `submitted` | Waiting for the advisor | Advisor acknowledges → `waiting_staff_review`, or returns it with a reason → `rejected`. Or the student withdraws it → `draft` |
| `waiting_staff_review` | Waiting for staff | Staff decide → `approved` or `rejected` |
| `rejected` | Returned for revision | Student edits and submits again → `submitted` |
| `approved` | Finished | None |

- The advisor's return helps when there is a mistake or the wrong advisor was chosen. The student can then change the advisor too.
- **Withdraw** helps when the student finds a mistake, the advisor never answers, or the advisor's account is blocked after the submit. It works only until the advisor answers.
- After a rejection, the student submits again and the proposal goes back to the advisor. Issue #17 plans this step for later: "Re-acknowledgement after staff rejection is a separate item for Sprint 2".

## Rules the backend must check

**The database does NOT enforce these.** If the backend code forgets one, nothing else stops it.

**Who can do what**
- Only active users in our `users` table can sign in (#14).
- Only project members, the assigned advisor and staff can open a proposal or its files (#5). ASSUMPTION: the advisor and staff cannot open a `draft`.
- Only a student can create a proposal. The creator is saved as leader at the same time (#15).
- `advisor_id` must be a user with the advisor role. Members must be students.
- Only the assigned advisor can acknowledge (#17). Only staff can approve (#18).
- Only the leader can withdraw, and only in `submitted`.
- Returning a proposal (`rejected`) always needs a reason. The assigned advisor can do it only in `submitted`, staff only in `waiting_staff_review` (#18).

**Status**
- Statuses can only change in the order shown above. Staff cannot review before the advisor acknowledges (#17).
- Students can edit only in `draft` or `rejected`.
- Only a `draft` can be deleted. The database only blocks deleting proposals that have `reviews` rows. That includes a draft that was returned before and then withdrawn, so refuse it with a clear message.
- Change a status only if it is still the old one (`UPDATE ... WHERE id = ? AND status = 'submitted'`). If no row changed, answer 409. So a withdraw and an acknowledge at the same moment cannot both work. For the advisor's actions, also add `AND advisor_id = ?`, in case the student has just chosen another advisor.
- A half-finished draft can be saved (#15), but the database always refuses an end date before the start date, a quantity of 0 or less and a negative price. The same goes for a plan step that ends before it starts, a number of people of 0 or less, and a percentage of 0 or less or above 100. Check these first and show a clear message.
- Save the status change, the `reviews` row (if there is one) and the `audit_logs` row together: all or nothing.

**Before submitting**
- All required fields and mandatory attachments are complete (#15). The list is in `openapi.yaml`, at `GET /proposals/{proposalId}/checklist` (ASSUMPTION: the form does not say what is required). The database only checks title, advisor and submit time.
- There is exactly one leader. The database blocks a second leader, but not a missing one.
- Every budget line is complete, and `quantity_2` and `unit_2` are both filled in or both empty.
- A line over 100,000 THB has a reason.
- No unit rate is above the announced limit (#16). The student chooses the limit, and the backend must check that it is right: same category, same `unit` and `unit_2`, correct date. If no limit fits the item, the student sets `no_rate_applies` instead.
- "Other" is not above 10% of all spending in the proposal, including "Other" itself (#16).

**Saving the form pages**
- Saving a page replaces its whole list: delete the old rows and add the new ones, all or nothing.
- **Except `activities`: update the saved rows and keep their `id`.** Budget lines point to them. If an activity row is deleted, the database deletes its budget lines too, so refuse to remove an activity that still has some.
- An activity `id` sent by the frontend must belong to this proposal.
- A CMU strategy goes in the CMU list and a faculty one in the faculty list. Only faculty strategies have `priority` and `percentage`. Only "other" has `other_text`.

**Keeping records**
- Log every view, status change and denied attempt (#5). Save a denied attempt separately, so cancelling the action does not cancel its log.
- Never edit `reviews` or `audit_logs` rows.
- Limits for the same thing must not have overlapping dates. Set `effective_to` on the old limit before adding a new one.
- When an attachment row is deleted, delete the stored file too.
- Use UTC time: run `SET time_zone = '+00:00'` on every database connection. Convert to Thai time only when showing it.

## Decided on 28 Dec 2026

The team left these choices to us.

| Question | Decision |
|---|---|
| Which database? | MySQL |
| Can the advisor return a proposal? (#17) | Yes, with a reason |
| Can the advisor write a comment when they acknowledge? | Yes, optional. It is saved in `reviews.reason` |
| Can the student withdraw a proposal? | Yes, the leader can, before the advisor answers. It goes back to `draft` |

## Open questions

| Question | What we assume for now |
|---|---|
| Status name after submitting? #15 says "Pending Advisor Acknowledgement", #17 says "Submitted" | `submitted` |
| Is "rejected" the same as "returned for revision"? | Yes, one status: `rejected` |
| Does CMU sign-in give us role and student ID? (#8) | Maybe not, so we store them ourselves |
| Are the price limits in the form's notes current, from which date, and who updates them? (#9) | Unknown, so `budget_rates` starts empty. The 6 categories come from the form |
| Which form fields and files are mandatory? (#11) | The form does not say. Our suggestion is in `openapi.yaml`. No file is mandatory |
| How long do we keep the audit log? (ask the TA) | Not decided, nothing is deleted automatically |

**New questions found while designing**

| Question | What we assume for now |
|---|---|
| What if the advisor has an old page open while the student withdraws, edits and submits again? The advisor could then acknowledge a version they have not seen | Not solved yet. Idea: the website sends back the `submittedAt` it showed, and the backend answers 409 if it has changed |
| Is the 10% for "Other" measured against the whole proposal or each activity? The form says "โครงการ/กิจกรรม" (project/activity). And does that total include "Other"? (#16) | The whole proposal, including "Other" |
| Can a student be added as a member before their first sign-in? | Yes, but their `users` row must exist first. Adding a member never creates it |
| Who creates the first `users` rows and sets each person's role? (#8) | Not decided. #8 suggests a role table managed by staff |
| Which date decides the price limit: saving, submitting or spending the money? (#16) | Today's Thai date while editing and on submit |
| What if a budget line has no announced limit? (#16) | The line is allowed |

**Answered by the form:** "over 100,000 THB" is about the total price (ราคารวม), not the price of one unit. Still ask: if one purchase is split into two lines of 80,000, should it be flagged? For now each line is checked alone, so it is not.

**New questions after reading the form**

| Question | What we assume for now |
|---|---|
| **A price above the announced limit:** block it, or allow it? #16 says it cannot be submitted. The form's ** note allows it with a reason and special approval. | **A: block it** (#16). To switch to **B: allow it with a reason**, only the backend check changes. The reason column already exists. The form puts ** only on speakers' pay, food, snacks, both kinds of accommodation, and souvenirs, so also ask if B is for these only. The form also says costs can be averaged but not above the announced rates |
| What is E-Project? (#10) | **Answered in the team's review:** it is the faculty's external system, as `prd.md` says. Staff copy the data into it by hand |
| What happens after staff approve? | `approved` is the last status in our system. Staff then copy the data into E-Project |
| Does Release 2 need an export file for staff? `prd.md` mentions a "system export" | Not in this design |
| The form has no student list and no advisor. Does the client want them as extra parts? | Yes, both are kept |
| Is the version of 4 Nov 2568 the one the client uses? | Yes |
| Can a project have more than one type, or more than one CMU strategy? | One type. Several CMU strategies |
| Must the faculty percentages add up to 100? | No |
| How should a project without sub-activities fill in sections 6, 8, 9 and 10? | It has one activity: the project itself |
| Where do a shared plan, or costs of the main project, go when there are also sub-activities? | In an extra activity with the main project's name. It needs no place or indicator of its own |
| What if a step has only a month, like "ตุลาคม 2569"? An approved sample does this | Save the first and last day of the month, but only when the day is not known yet: the form asks for exact dates on event days. The website shows one full month as "ตุลาคม 2569", not "1–31 ตุลาคม", so staff do not think it is a 31-day event |
| Must income and spending be equal? | No, we only show both totals |
| Who fills in รหัสงบประมาณ and the income codes (แผนงาน, หมวดเงิน, รหัสโครงการ): the student or staff? | The student can, but they are not required |
| Section 11 talks about วัตถุประสงค์ (objectives), but the form has no field for them. Where do students write them? | In `description` (section 3) |
| Do we still need `proposals.start_date` and `end_date`? They are not on the form. | Kept, because the backend uses them, but not required |

## Price limits in the form's notes

**From the form's notes, confirm with staff.** They are not in the database: we do not know their start dates or if they are still current.

- **Source named on the form:** ประกาศคณะวิศวกรรมศาสตร์ฯ เรื่อง อัตราค่าใช้จ่ายในการดำเนินงานของคณะวิศวกรรมศาสตร์ มหาวิทยาลัยเชียงใหม่.
- **Link printed on the form:** `http://finance.eng.cmu.ac.th/web/wp-content/uploads/2016/01/document_05_2016_2.pdf`. It did not open on 25 Dec 2026 (404), so ask staff for the current version.
- The form also says "ถัวเฉลี่ยจ่ายได้ แต่ไม่เกินอัตราตามประกาศ": costs can be averaged, but not above the announced rates.

"Fits" = `budget_rates` can save this limit (`unit` / `unit_2`). All limits are in baht.

| Item | Limit | Fits? |
|---|---|---|
| ค่าตอบแทนวิทยากร (speaker), per คน / ชั่วโมง | Lecture 600, practice 300 | Yes |
| ค่าล่วงเวลา (overtime), per คน / ชั่วโมง | Weekday 50, holiday 60 | Price: yes. **No: at most 4 hours a day on weekdays, 7 on holidays** |
| ค่าตอบแทนกรรมการดำเนินงาน (committee), per คน | International: committee 2,000, staff 1,000. National: committee 1,000, staff 500 | Yes |
| อาหาร (food), per คน / มื้อ | Government place 120, private place 400 | Price: yes. **No: at most 800 per person per day at a private place** when there is more than 1 meal |
| อาหารว่าง (snack), per คน / มื้อ | 40 | Yes |
| ค่าที่พัก and ค่าที่พักวิทยากรภายนอก (accommodation), per คน / คืน | ข้าราชการ: ศาสตราจารย์ 2,500, รองศาสตราจารย์ 2,000, ผู้ช่วยศาสตราจารย์/อาจารย์ 1,500. พนักงาน: ศาสตราจารย์/รองศาสตราจารย์ 2,000, อาจารย์/ผู้ช่วยศาสตราจารย์/สายปฏิบัติกลุ่มทั่วไป 1,500, สายปฏิบัติการกลุ่มบริการทั่วไป 1,000 | **Not directly:** the limit is per person per night, but the form's sum is rooms x days. Ask staff how to compare |
| ค่าเบี้ยเลี้ยง (daily allowance), per คน / วัน | ศาสตราจารย์/รองศาสตราจารย์ 270, ผู้ช่วยศาสตราจารย์ and others 240 | Yes |
| ค่าของที่ระลึก (souvenir), per ชิ้น | Foreign speaker 3,000, Thai speaker 1,500 | Price: yes. **No: "per piece per person"** |
| ค่าเช่า (vehicle), per คัน / วัน, without fuel | Van 2,000, four-wheel drive 3,000 (highlighted on the form: ask why), bus 15,000 | Price: yes. "Without fuel" can only be written in the name |

- Overtime and daily allowance are written as fixed prices, not as "at most". We treat them as limits (ASSUMPTION).
- The table cannot check who the person is (such as รองศาสตราจารย์) or if the place is private. The student chooses the limit, and staff check it.
