-- Student E-Project: database design, Release 1 (SECOND DRAFT: follows form QF-AD-100-04, sections 1-11)
-- For MySQL 8.0.16 or newer (older versions ignore CHECK rules, and MariaDB is not the same).
-- First create an EMPTY database and select it, then run this file once, top to bottom.
-- After that, run form-data.sql: it adds the choices printed on the form.
--
-- If it stops halfway: MySQL keeps the tables it already made. Fix the problem,
-- delete that database, create a new empty one and run the file again.
-- Only do this while there is no real data in it.
--
-- Strict SQL mode must be ON (it is by default), or MySQL may change bad values instead of refusing them.
-- All times are UTC. The backend must run SET time_zone = '+00:00' on every connection.
--
-- Words used here:
--   PRIMARY KEY = the unique ID of a row
--   FOREIGN KEY = a link to a row in another table (MySQL also makes an index for it)
--   INDEX       = makes a common search faster
--   CHECK       = a rule: the database refuses rows that break it
--   ENUM        = only the listed values are allowed
--   ON DELETE RESTRICT = refuse to delete a row that is still in use
--   ON DELETE CASCADE  = also delete the rows that belong to it
--   REGEXP '[^[:space:]]' = has at least one character that is not a space, tab or new line
--   utf8mb4 = supports Thai. as_ci = tone marks matter, capital letters do not
--   ASSUMPTION  = the team has not confirmed this yet
--   [S6]        = section 6 of form QF-AD-100-04. The Thai words after it are the form's own words.
--
-- Not saved here: the GREY parts of the form (filled in after the project), and room booking.
-- Lists (steps, places, budget lines...) are shown in the order of their id, unless a table says otherwise.

-- 1. USERS: people allowed to use the website
-- No password column: CMU Account checks the password, not us.
CREATE TABLE users (
    id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,  -- automatic number
    cmu_account VARCHAR(255) NOT NULL,
    full_name   VARCHAR(255),
    -- ASSUMPTION (#8): CMU sign-in may not give us these two, so we keep our own copy.
    student_id  VARCHAR(20),  -- empty (NULL) for advisors and staff
    role        ENUM('student', 'advisor', 'staff') NOT NULL,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,  -- FALSE = blocked (use this, do not delete)
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_users_cmu_account UNIQUE (cmu_account),
    CONSTRAINT uq_users_student_id UNIQUE (student_id),
    -- Not empty, and no spaces anywhere.
    CONSTRAINT chk_users_account_no_spaces CHECK (
        cmu_account <> '' AND cmu_account NOT REGEXP '[[:space:]]'
    ),
    -- Small letters only. BINARY = compare exactly, so 'A' and 'a' are different.
    CONSTRAINT chk_users_account_lowercase CHECK (
        CAST(cmu_account AS BINARY) = CAST(LOWER(cmu_account) AS BINARY)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 2. PROPOSALS: one row per project proposal, with the form fields that have only one answer
CREATE TABLE proposals (
    id           BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    -- These can be empty (NULL), so an unfinished draft can be saved.
    title        VARCHAR(500),  -- [S1] ชื่อโครงการหลัก
    -- [S1] ประเภทโครงการ: routine = ประจำ, strategic = กลยุทธ์, special = เฉพาะกิจ
    -- ASSUMPTION: only one type can be ticked.
    project_type ENUM('routine', 'strategic', 'special'),
    coordinating_unit VARCHAR(255),  -- [S2] หน่วยงานประสานและกำกับ
    responsible_unit  VARCHAR(255),  -- [S2] หน่วยงานรับผิดชอบหลัก
    joint_units       VARCHAR(500),  -- [S2] หน่วยงานร่วมรับผิดชอบ (can name several)
    kpi_owner         VARCHAR(255),  -- [S2] ผู้กำกับดูแลตัวชี้วัด (KPI OWNER) รองคณบดี/ผู้ช่วยคณบดี
    description       TEXT,          -- [S3] หลักการและเหตุผล (principle and reasons)
    expected_results  TEXT,          -- [S11] ผลที่คาดว่าจะได้รับ
    -- Not on the form: its dates are in activity_plan_steps. Kept because the backend already uses them.
    start_date   DATE,
    end_date     DATE,
    advisor_id   BIGINT,  -- not on the form, but the team's tasks need it (#15, #17)
    -- ASSUMPTION: 'submitted' = waiting for the advisor (#15 and #17 use different names).
    -- ASSUMPTION: 'rejected' = returned for revision. The student can edit and resubmit.
    status       ENUM('draft', 'submitted', 'waiting_staff_review', 'approved', 'rejected')
                 NOT NULL DEFAULT 'draft',
    submitted_at DATETIME,  -- time of the latest submit
    created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Updates itself when this row changes (not when rows in other tables change).
    updated_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_proposals_advisor_status (advisor_id, status),     -- the advisor's list
    INDEX idx_proposals_status_submitted (status, submitted_at), -- the staff list
    CONSTRAINT fk_proposals_advisor
        FOREIGN KEY (advisor_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT chk_proposals_dates CHECK (end_date >= start_date),
    -- Safety net: outside draft/rejected, these basics must be filled in.
    CONSTRAINT chk_proposals_basics CHECK (
        status IN ('draft', 'rejected')
        OR (title IS NOT NULL AND title REGEXP '[^[:space:]]'
            AND advisor_id IS NOT NULL
            AND submitted_at IS NOT NULL)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 3. PROPOSAL_MEMBERS: which students are in which proposal (not on the form, needed for access rules #5)
CREATE TABLE proposal_members (
    proposal_id BIGINT NOT NULL,
    user_id     BIGINT NOT NULL,
    member_role ENUM('leader', 'member') NOT NULL DEFAULT 'member',
    -- Calculated: 1 for the leader, empty (NULL) for others. Do not write to it.
    leader_slot TINYINT GENERATED ALWAYS AS (IF(member_role = 'leader', 1, NULL)) STORED,
    added_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (proposal_id, user_id),  -- the same person cannot be added twice
    -- At most one leader: UNIQUE refuses a second 1, but allows many NULLs.
    CONSTRAINT uq_members_one_leader UNIQUE (proposal_id, leader_slot),
    CONSTRAINT fk_members_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    CONSTRAINT fk_members_user
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 4. STRATEGIES: the choices printed in sections 4 and 5 (filled by form-data.sql)
CREATE TABLE strategies (
    id        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    level     ENUM('cmu', 'faculty') NOT NULL,  -- cmu = [S4] university, faculty = [S5] Engineering
    number    INT,                              -- ยุทธศาสตร์ที่ ... (empty for "other")
    name      VARCHAR(500) NOT NULL,
    is_other  BOOLEAN NOT NULL DEFAULT FALSE,   -- TRUE = [S4] อื่นๆ (โปรดระบุ), the student writes the text
    is_active BOOLEAN NOT NULL DEFAULT TRUE,    -- FALSE = hide from new proposals

    CONSTRAINT uq_strategies_number UNIQUE (level, number),
    CONSTRAINT uq_strategies_name UNIQUE (level, name),
    CONSTRAINT chk_strategies_name CHECK (name REGEXP '[^[:space:]]')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 5. PROPOSAL_STRATEGIES: which strategies a proposal supports
CREATE TABLE proposal_strategies (
    proposal_id BIGINT NOT NULL,
    strategy_id BIGINT NOT NULL,
    other_text  VARCHAR(500),   -- [S4] only for "other": what the student wrote
    -- Only for faculty strategies [S5]. The backend must leave these two empty for CMU strategies.
    priority    INT,            -- เรียงลำดับความสำคัญ: 1 = most important
    percentage  DECIMAL(5,2),   -- เปอร์เซ็นต์ความสอดคล้อง

    PRIMARY KEY (proposal_id, strategy_id),  -- the same strategy cannot be chosen twice
    CONSTRAINT uq_proposal_strategies_priority UNIQUE (proposal_id, priority),  -- no two with the same place
    CONSTRAINT fk_proposal_strategies_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    CONSTRAINT fk_proposal_strategies_strategy
        FOREIGN KEY (strategy_id) REFERENCES strategies (id) ON DELETE RESTRICT,
    CONSTRAINT chk_proposal_strategies_priority CHECK (priority >= 1),
    CONSTRAINT chk_proposal_strategies_percentage CHECK (percentage > 0 AND percentage <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 6. ACTIVITIES: the activities of a project [S1] กิจกรรมย่อย
-- Sections 6, 8, 9 and the expenses in 10 are filled in for each activity.
-- ASSUMPTION: a project without sub-activities still has ONE activity here: the project itself.
CREATE TABLE activities (
    id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    proposal_id BIGINT NOT NULL,
    position    INT NOT NULL,  -- กิจกรรมที่ 1, 2, ... Show activities in this order.
    name        VARCHAR(500),

    -- Needed by budget_items, so a budget line cannot point to an activity of another proposal.
    CONSTRAINT uq_activities_proposal_id UNIQUE (proposal_id, id),
    CONSTRAINT fk_activities_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    CONSTRAINT chk_activities_position CHECK (position >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 7. ACTIVITY_PLAN_STEPS: the work plan of an activity [S6] แผนการดำเนินงาน
CREATE TABLE activity_plan_steps (
    id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    activity_id BIGINT NOT NULL,
    -- before = แผนก่อนจัดกิจกรรม, during = แผนจัดกิจกรรม, after = แผนสรุปและประเมินโครงการ
    phase       ENUM('before', 'during', 'after') NOT NULL,
    details     VARCHAR(1000),  -- การดำเนินงาน
    -- ระยะเวลาดำเนินงาน. For 'during' these are the exact event days. One day = the same date twice.
    -- Only if the day is not known yet: the first and last day of the month.
    start_date  DATE,
    end_date    DATE,
    note        VARCHAR(1000),  -- หมายเหตุ

    CONSTRAINT fk_plan_steps_activity
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE,
    CONSTRAINT chk_plan_steps_dates CHECK (end_date >= start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 8. ACTIVITY_PLACES: where an activity happens [S8] สถานที่ดำเนินโครงการ
-- Only text. This does NOT book a room.
CREATE TABLE activity_places (
    id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    activity_id BIGINT NOT NULL,
    name        VARCHAR(255),  -- ชื่อสถานที่
    location    VARCHAR(500),  -- ตำแหน่งที่ตั้ง เช่น ตำบล/อำเภอ/จังหวัด

    CONSTRAINT fk_places_activity
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 9. ACTIVITY_INDICATORS: how we measure success [S9] ตัวชี้วัดความสำเร็จของโครงการ
CREATE TABLE activity_indicators (
    id             BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    activity_id    BIGINT NOT NULL,
    -- faculty = ตัวชี้วัดที่กำหนดโดยคณะ, other = ตัวชี้วัดอื่นๆ
    indicator_type ENUM('faculty', 'other') NOT NULL,
    name           VARCHAR(500),
    target_value   VARCHAR(255),  -- ค่าเป้าหมาย. Text, because it can be "80%" or "40 people".

    CONSTRAINT fk_indicators_activity
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 10. PARTICIPANT_GROUPS: who the project is for, and how many people [S7]
CREATE TABLE participant_groups (
    id           BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    proposal_id  BIGINT NOT NULL,
    group_type   ENUM('target', 'related') NOT NULL,  -- target = 7.1 กลุ่มเป้าหมาย, related = 7.2 ผู้ที่เกี่ยวข้อง
    description  VARCHAR(500),  -- who, e.g. ผู้บริหาร/บุคลากร/นักศึกษา
    people_count INT,           -- จำนวน ... คน

    CONSTRAINT fk_participants_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    CONSTRAINT chk_participants_count CHECK (people_count > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 11. ATTACHMENTS: details of uploaded files (the files are stored somewhere else)
CREATE TABLE attachments (
    id            BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    proposal_id   BIGINT NOT NULL,
    uploaded_by   BIGINT NOT NULL,
    -- ASSUMPTION (#11): the form does not list any mandatory documents, so any text is allowed.
    document_type VARCHAR(100) NOT NULL,
    file_name     VARCHAR(255) NOT NULL,  -- the name the student sees
    -- Where the file is stored. utf8mb4_bin = capital letters matter here.
    storage_key   VARCHAR(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    mime_type     VARCHAR(255) NOT NULL,  -- kind of file, e.g. application/pdf
    size_bytes    BIGINT NOT NULL,
    uploaded_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_attachments_storage_key UNIQUE (storage_key),
    CONSTRAINT fk_attachments_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    CONSTRAINT fk_attachments_uploader
        FOREIGN KEY (uploaded_by) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT chk_attachments_type CHECK (document_type REGEXP '[^[:space:]]'),
    CONSTRAINT chk_attachments_name CHECK (file_name REGEXP '[^[:space:]]'),
    CONSTRAINT chk_attachments_key CHECK (storage_key REGEXP '[^[:space:]]'),
    CONSTRAINT chk_attachments_size CHECK (size_bytes > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 12. BUDGET_CATEGORIES: the 6 types of spending in [S10] (filled by form-data.sql)
CREATE TABLE budget_categories (
    id         BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(200) NOT NULL,
    is_other   BOOLEAN NOT NULL DEFAULT FALSE,  -- TRUE = the "Other" category (10% rule)
    -- Calculated: 1 for "Other", empty (NULL) for the rest. Do not write to it.
    other_slot TINYINT GENERATED ALWAYS AS (IF(is_other, 1, NULL)) STORED,
    is_active  BOOLEAN NOT NULL DEFAULT TRUE,   -- FALSE = hide from new proposals

    CONSTRAINT uq_categories_name UNIQUE (name),
    CONSTRAINT uq_categories_one_other UNIQUE (other_slot),  -- at most one "Other"
    CONSTRAINT chk_categories_name CHECK (name REGEXP '[^[:space:]]')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 13. BUDGET_RATES: announced price limits
-- New announcement: first set effective_to (the last day) on the old row, then add a new row.
-- If you skip the first step, both limits count as valid. No code change needed.
-- ASSUMPTION (#9): starts empty. The form's notes show limits, but not their start dates or
-- if they are still current. They are listed in er-diagram.md: confirm them with staff first.
CREATE TABLE budget_rates (
    id              BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    category_id     BIGINT NOT NULL,
    rate_name       VARCHAR(200) NOT NULL,   -- what the limit is for
    unit            VARCHAR(50) NOT NULL,    -- the limit is "per" this, e.g. คน
    unit_2          VARCHAR(50),             -- and also "per" this, e.g. มื้อ (empty = not needed)
    max_unit_rate   DECIMAL(12,2) NOT NULL,  -- THB, exact decimals
    effective_from  DATE NOT NULL,           -- first day it applies
    effective_to    DATE,                    -- last day it applies (empty = still in use)
    source_document VARCHAR(500) NOT NULL,   -- the official announcement

    -- No duplicate limits. unit_2 is not part of this check, so give each limit its own rate_name
    -- (e.g. 'อาหาร ต่อมื้อ' and 'อาหาร ต่อวัน').
    CONSTRAINT uq_rates_no_duplicate UNIQUE (category_id, rate_name, unit, effective_from),
    CONSTRAINT fk_rates_category
        FOREIGN KEY (category_id) REFERENCES budget_categories (id) ON DELETE RESTRICT,
    CONSTRAINT chk_rates_name CHECK (rate_name REGEXP '[^[:space:]]'),
    CONSTRAINT chk_rates_unit CHECK (unit REGEXP '[^[:space:]]'),
    CONSTRAINT chk_rates_unit_2 CHECK (unit_2 REGEXP '[^[:space:]]'),
    CONSTRAINT chk_rates_source CHECK (source_document REGEXP '[^[:space:]]'),
    CONSTRAINT chk_rates_max CHECK (max_unit_rate >= 0),
    CONSTRAINT chk_rates_dates CHECK (effective_to >= effective_from)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 14. INCOME_SOURCES: where the money comes from [S10] ประมาณการรายรับ
CREATE TABLE income_sources (
    id             BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    proposal_id    BIGINT NOT NULL,
    -- faculty_income = เงินรายได้, government = เงินแผ่นดิน, other = อื่นๆ (โปรดระบุ)
    source_type    ENUM('faculty_income', 'government', 'other') NOT NULL,
    -- These four are for faculty_income and government:
    plan_name      VARCHAR(255),   -- แผนงาน
    work_name      VARCHAR(255),   -- งาน/กิจกรรม
    money_category VARCHAR(255),   -- หมวดเงิน
    project_code   VARCHAR(100),   -- รหัสโครงการ
    other_text     VARCHAR(500),   -- only for other: what the student wrote
    amount         DECIMAL(12,2),  -- วงเงิน (บาท)

    CONSTRAINT fk_income_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    CONSTRAINT chk_income_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 15. BUDGET_ITEMS: the lines of a proposal's spending table [S10] ประมาณการรายจ่าย
-- The form multiplies up to three numbers:
--   food:     quantity 50 (คน)   x quantity_2 2 (มื้อ)      x unit_rate 120 = 12,000
--   souvenir: quantity 2  (ชิ้น)  x quantity_2 is left empty  x unit_rate 500 = 1,000
CREATE TABLE budget_items (
    id             BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    proposal_id    BIGINT NOT NULL,
    -- These can be empty (NULL) while the proposal is a draft.
    activity_id    BIGINT,  -- which activity this money is for
    category_id    BIGINT,
    budget_rate_id BIGINT,  -- the limit that applies (empty = no limit linked)
    -- TRUE = the student says no announced limit fits this item. Staff should check these lines.
    no_rate_applies BOOLEAN NOT NULL DEFAULT FALSE,
    description    VARCHAR(500),   -- รายการ
    quantity       DECIMAL(10,2),  -- the first number
    unit           VARCHAR(50),    -- what it counts, e.g. คน, ห้อง, ชิ้น
    quantity_2     DECIMAL(10,2),  -- the second number, if the form's sum has one
    unit_2         VARCHAR(50),    -- what it counts, e.g. มื้อ, วัน, ชั่วโมง
    unit_rate      DECIMAL(12,2),  -- the price in THB, e.g. for one person for one meal
    budget_code    VARCHAR(100),   -- รหัสงบประมาณ. ASSUMPTION: optional, we do not know who fills it in
    -- เหตุผลความจำเป็น: why this line needs special approval. The backend checks when it is required.
    special_approval_reason VARCHAR(1000),

    -- The database calculates the next two. The backend must not write to them.
    -- No second number and no second unit: multiply by 1.
    -- A second unit but no number yet: unfinished, so the total stays empty.
    line_total     DECIMAL(28,2) GENERATED ALWAYS AS (
        ROUND(quantity * IF(quantity_2 IS NULL AND unit_2 IS NULL, 1, quantity_2) * unit_rate, 2)
    ) STORED,
    -- The form says ราคารวม (total price) มากกว่า 100,000 บาท. Exactly 100,000 is not flagged.
    -- The 100,000 is written into this table: changing it means changing the table.
    -- IFNULL(..., FALSE) = not flagged while numbers are missing.
    requires_special_approval BOOLEAN
                   GENERATED ALWAYS AS (IFNULL(line_total > 100000, FALSE)) STORED NOT NULL,

    CONSTRAINT fk_items_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE,
    -- Both columns together: the activity must belong to the SAME proposal as this line.
    CONSTRAINT fk_items_activity
        FOREIGN KEY (proposal_id, activity_id) REFERENCES activities (proposal_id, id) ON DELETE CASCADE,
    CONSTRAINT fk_items_category
        FOREIGN KEY (category_id) REFERENCES budget_categories (id) ON DELETE RESTRICT,
    CONSTRAINT fk_items_rate
        FOREIGN KEY (budget_rate_id) REFERENCES budget_rates (id) ON DELETE RESTRICT,
    -- A line cannot have a limit and also say that no limit applies.
    CONSTRAINT chk_items_no_rate CHECK (NOT no_rate_applies OR budget_rate_id IS NULL),
    CONSTRAINT chk_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_items_quantity_2 CHECK (quantity_2 > 0),
    CONSTRAINT chk_items_unit_rate CHECK (unit_rate >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 16. REVIEWS: history of advisor and staff decisions (add rows, never change old ones)
CREATE TABLE reviews (
    id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    proposal_id BIGINT NOT NULL,
    reviewer_id BIGINT NOT NULL,
    -- 'acknowledged' is for the advisor. 'approved' is for staff.
    -- 'rejected' = returned with a reason, by staff or the advisor.
    -- A student's withdraw is not a decision: it is only in audit_logs.
    decision    ENUM('acknowledged', 'approved', 'rejected') NOT NULL,
    reason      TEXT,  -- shown to the student. For 'acknowledged' = the advisor's comment (can be empty)
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_reviews_proposal_time (proposal_id, created_at),
    -- RESTRICT: a proposal that has been reviewed cannot be deleted.
    CONSTRAINT fk_reviews_proposal
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE RESTRICT,
    CONSTRAINT fk_reviews_reviewer
        FOREIGN KEY (reviewer_id) REFERENCES users (id) ON DELETE RESTRICT,
    -- A rejection must have a real reason, not empty and not just spaces.
    CONSTRAINT chk_reviews_reject_reason CHECK (
        decision <> 'rejected' OR (reason IS NOT NULL AND reason REGEXP '[^[:space:]]')
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;

-- 17. AUDIT_LOGS: who did what, and when, including denied attempts
-- ASSUMPTION: how long to keep these rows is not decided yet (ask the TA).
CREATE TABLE audit_logs (
    id                BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id           BIGINT,        -- empty = not one of our users
    attempted_account VARCHAR(255),  -- account name used, when that person is not in users
    action            VARCHAR(50) NOT NULL,  -- e.g. sign_in, view_proposal
    outcome           ENUM('allowed', 'denied') NOT NULL,
    -- Not a link (no FOREIGN KEY) on purpose: we must be able to log an attempt to open
    -- a proposal that does not exist, and keep the log after a draft is deleted.
    proposal_id       BIGINT,
    -- Only for status changes:
    old_status        ENUM('draft', 'submitted', 'waiting_staff_review', 'approved', 'rejected'),
    new_status        ENUM('draft', 'submitted', 'waiting_staff_review', 'approved', 'rejected'),
    created_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_audit_proposal_time (proposal_id, created_at),
    INDEX idx_audit_user_time (user_id, created_at),
    INDEX idx_audit_time (created_at),  -- to find old rows for clean-up
    CONSTRAINT fk_audit_user
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT chk_audit_action CHECK (action REGEXP '[^[:space:]]'),
    -- An allowed action must always have a known user. Only denied ones may not.
    CONSTRAINT chk_audit_allowed_user CHECK (outcome = 'denied' OR user_id IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_ci;
