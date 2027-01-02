# Architecture

Last updated: 2027-01-03 | Version: srds-p2

## 1. System context (C4 level 1)

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontSize": "16px", "lineColor": "#64748b", "edgeLabelBackground": "#ffffff", "textColor": "#334155"}, "flowchart": {"curve": "basis", "nodeSpacing": 45, "rankSpacing": 65}}}%%
flowchart TB
student(["<b>Student</b><br/>Person"]):::person
advisor(["<b>Project advisor</b><br/>Person"]):::person
staff(["<b>Department staff</b><br/>Person"]):::person

sys("<b>Student e-Project</b><br/>System"):::system

sso("<b>CMU Account</b><br/>External system"):::external
mail("<b>Email service (Release 2)</b><br/>External system"):::external
eproject("<b>Faculty e-Project</b><br/>External system"):::external

student -->|"Submits proposals"| sys
advisor -->|"Acknowledges or returns"| sys
staff -->|"Reviews, copies export"| sys
sys -->|"Signs in via"| sso
sys -.->|"Sends status emails<br/>(Release 2)"| mail
staff -->|"Pastes proposal<br/>fields by hand"| eproject

classDef person fill:#e0e7ff,stroke:#6366f1,stroke-width:1.5px,color:#1e1b4b
classDef system fill:#4f46e5,stroke:#4f46e5,color:#ffffff
classDef external fill:#f8fafc,stroke:#94a3b8,stroke-width:1.5px,stroke-dasharray:5 4,color:#334155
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
%%{init: {"theme": "base", "themeVariables": {"fontSize": "16px", "lineColor": "#64748b", "edgeLabelBackground": "#ffffff", "textColor": "#334155"}, "flowchart": {"curve": "basis", "nodeSpacing": 35, "rankSpacing": 65, "subGraphTitleMargin": {"top": 8, "bottom": 20}}}}%%
flowchart TB
student(["<b>Student</b><br/>Person"]):::person
advisor(["<b>Project advisor</b><br/>Person"]):::person
staff(["<b>Department staff</b><br/>Person"]):::person

subgraph b["<b>Student e-Project</b>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;"]
  web("<b>Web app</b><br/>React"):::system
  api("<b>Backend API</b><br/>Node.js + Express 5"):::system
  db[("<b>Database</b><br/>MySQL 8")]:::system
  files("<b>File storage</b><br/>S3-compatible<br/>object storage"):::system
end

sso("<b>CMU Account</b><br/>External system"):::external
mail("<b>Email service<br/>(Release 2)</b><br/>External system"):::external
eproject("<b>Faculty e-Project</b><br/>External system"):::external

student -->|"Writes<br/>proposals<br/>HTTPS"| web
advisor -->|"Acknowledges<br/>or returns<br/>HTTPS"| web
staff -->|"Reviews, exports<br/>HTTPS"| web
staff -->|"Pastes fields"| eproject
web -->|"Calls<br/>HTTPS/JSON"| api
api -->|"Reads, writes<br/>SQL"| db
api -->|"Stores files<br/>HTTPS"| files
api --->|"Signs in via<br/>HTTPS/OAuth"| sso
api -..->|"Sends emails<br/>HTTPS (planned)"| mail

classDef person fill:#e0e7ff,stroke:#6366f1,stroke-width:1.5px,color:#1e1b4b
classDef system fill:#4f46e5,stroke:#4f46e5,color:#ffffff
classDef external fill:#f8fafc,stroke:#94a3b8,stroke-width:1.5px,stroke-dasharray:5 4,color:#334155
style b fill:#ffffff,stroke:#c7d2fe,stroke-width:1.5px,color:#3730a3
```

| Container | Technology | Responsibility | Runs on (staging / production) |
|---|---|---|---|
| Web app | React | Shows the proposal form, review pages, status and export view. | Vercel / Faculty VM |
| Backend API | Node.js + Express 5 (JavaScript), REST API | Handles sign-in, access rules, budget checks and review steps. | Render / Faculty VM |
| Database | MySQL 8 | Stores users, roles, proposals, reviews and the audit log. | Aiven for MySQL / Faculty VM |
| File storage | S3-compatible object storage (Cloudflare R2 for staging) | Keeps the files attached to proposals. | Cloudflare R2 / Faculty VM |
