# Architecture

Last updated: 2027-01-03 | Version: srds-p2

## 1. System context (C4 level 1)

```mermaid
C4Context
title System context: Student e-Project (Team RAEK)

Person(student, "Student", "Prepares and submits project proposals")
Person(advisor, "Project advisor", "Acknowledges proposals or returns them with a reason")
Person(staff, "Department staff", "Reviews proposals and transfers approved data")

System_Ext(sso, "CMU Account", "Signs users in")
System(sys, "Student e-Project", "Guides proposal writing, checks budget rules, tracks review status")
System_Ext(eproject, "Faculty e-Project", "Official faculty system for project approval")

System_Ext(mail, "Email service (Release 2)", "Delivers status notifications")

Rel(student, sys, "Submits proposals")
Rel(advisor, sys, "Acknowledges or returns")
Rel(staff, sys, "Reviews, copies export")
Rel(staff, eproject, "Pastes proposal fields by hand")
Rel(sys, sso, "Signs in via")
Rel(sys, mail, "Sends status emails (Release 2)")

UpdateRelStyle(student, sys, $offsetX="-110", $offsetY="0")
UpdateRelStyle(advisor, sys, $offsetX="5", $offsetY="-20")
UpdateRelStyle(staff, sys, $offsetX="28", $offsetY="15")
UpdateRelStyle(staff, eproject, $offsetX="5", $offsetY="-25")
UpdateRelStyle(sys, sso, $offsetX="-32", $offsetY="-15")
UpdateRelStyle(sys, mail, $offsetX="10", $offsetY="10")
UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")
```

| Element | Type | Description |
|---|---|---|
| Student | Person | Fills in the QF-AD-100-04 proposal, submits it, tracks its status and revises it when it is returned. |
| Project advisor | Person | Reviews a proposal before staff do: acknowledges it (comment optional) or returns it with a reason. Reviews it again after a staff-requested revision. |
| Department staff | Person | Approves a proposal or returns it with a reason, then copies the exported fields into the faculty e-Project. |
| Student e-Project | System | Our web system: guides proposal writing, checks budget rules, runs the review steps and exports approved data. |
| CMU Account | External system | The university login that students, advisors and staff use to sign in. |
| Faculty e-Project | External system | The faculty's official project system. Staff paste data into it by hand; our system does not connect to it. |
| Email service (Release 2) | External system | Delivers status emails to users. Planned for Release 2. |

## 2. Containers (C4 level 2)

```mermaid
C4Container
title Containers: Student e-Project (Team RAEK)
Person(student, "Student", "Submits proposals")
Person(advisor, "Project advisor", "Acknowledges or returns")
Person(staff, "Department staff", "Reviews and exports")
System_Ext(eproject, "Faculty e-Project", "Official faculty system")
System_Boundary(b, "Student e-Project") {
  Container(web, "Web app", "React", "Forms, review pages, status and export view")
  Container(api, "Backend API", "Node.js + Express 5", "Sign-in, access rules, budget checks, review steps")
  Boundary(d1, "Data") {
    ContainerDb(db, "Database", "MySQL 8", "Users, roles, proposals, reviews, audit log")
  }
  Boundary(d2, "Files") {
    Container(files, "File storage", "S3-compatible object storage", "Uploaded attachments")
  }
}
Boundary(ext, "External services") {
  System_Ext(sso, "CMU Account", "Signs users in")
  Boundary(r2, "Planned") {
    System_Ext(mail, "Email service (Release 2)", "Delivers status emails")
  }
}
Rel(student, web, "Writes proposals", "HTTPS")
Rel(advisor, web, "Acknowledges or returns", "HTTPS")
Rel(staff, web, "Reviews, exports", "HTTPS")
Rel(staff, eproject, "Pastes fields")
Rel(web, api, "Calls", "HTTPS/JSON")
Rel(api, db, "Reads, writes", "SQL")
Rel(api, files, "Stores files", "HTTPS")
Rel(api, sso, "Signs in via", "HTTPS/OAuth")
Rel(api, mail, "Sends emails", "HTTPS (planned)")
UpdateRelStyle(student, web, $offsetX="-100", $offsetY="-30")
UpdateRelStyle(advisor, web, $offsetX="-75", $offsetY="-50")
UpdateRelStyle(staff, web, $offsetX="30", $offsetY="-30")
UpdateRelStyle(staff, eproject, $offsetX="-35", $offsetY="-15")
UpdateRelStyle(web, api, $offsetX="-35", $offsetY="-35")
UpdateRelStyle(api, db, $offsetX="-90", $offsetY="-10")
UpdateRelStyle(api, files, $offsetX="10", $offsetY="-20")
UpdateRelStyle(api, sso, $offsetX="-30", $offsetY="-35")
UpdateRelStyle(api, mail, $offsetX="-10", $offsetY="-10")
UpdateLayoutConfig($c4ShapeInRow="4", $c4BoundaryInRow="2")
```

| Container | Technology | Responsibility | Runs on (staging / production) |
|---|---|---|---|
| Web app | React | Shows the proposal form, review pages, status and export view. | Vercel / Faculty VM |
| Backend API | Node.js + Express 5 (JavaScript), REST API | Handles sign-in, access rules, budget checks and review steps. | Render / Faculty VM |
| Database | MySQL 8 | Stores users, roles, proposals, reviews and the audit log. | Aiven for MySQL / Faculty VM |
| File storage | S3-compatible object storage (Cloudflare R2 for staging) | Keeps the files attached to proposals. | Cloudflare R2 / Faculty VM |
