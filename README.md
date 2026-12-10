IfError(
    If(
        Office365Users.UserPhotoMetadata(
            ThisItem.EmployeeEmail
        ).HasPhoto,
        Office365Users.UserPhotoV2(
            ThisItem.EmployeeEmail
        ),
        avatar_icon
    ),
    avatar_icon
)

# Microsoft 365 Integration & Productivity Tools – Advanced

**Building intelligent and integrated digital workplace solutions with Microsoft Power Platform**

Course files for a two-day, instructor-led corporate programme by **Fakhrul Syahmi** (Mufasyah Consultant). Participants build an **Employee Request Management System (ERMS)** for a fictional Malaysian company, **NovaTrade Sdn Bhd**. The system is made of:

- a Power Apps canvas app
- an approval workflow in Power Automate
- Outlook and Teams notifications
- a Power BI management dashboard
- generative AI as a development assistant

Every lab is designed for a **restricted corporate environment**:

- standard Microsoft 365 licence
- standard connectors only
- no paid Microsoft 365 Copilot
- no rights to create SharePoint sites

---

## Repository contents

```
data/
  ERMS_App_Data_Source.xlsx     Data source for the app and flow (Labs 1–2, capstone)
  ERMS_Analytics_Dataset.xlsx   One year of request history for Power BI (Lab 3, capstone)
snippets/
  power-apps/                   Power Fx formulas for Lab 1
  power-automate/               Expressions for Lab 2 and the reminder flow
  power-bi/                     Power Query M and DAX for Lab 3
  json/                         SharePoint column formatting and a Teams adaptive card
```

The snippets let you copy formulas instead of typing them from the slides. Copy them into **your own** app, flow or report and adjust names if yours differ.

---

## Before the course

1. Sign in with your work account to:
   - [make.powerapps.com](https://make.powerapps.com)
   - [make.powerautomate.com](https://make.powerautomate.com)
   - [app.powerbi.com](https://app.powerbi.com)
2. Install **Power BI Desktop** (free, Windows).
3. Download both files from `data/`. Upload them to your own **OneDrive for Business**, for example to a folder called `ERMS`.
4. Use **your own copy** of each file. Excel Online is not built for several people writing to the same file.

---

## The datasets

### `ERMS_App_Data_Source.xlsx` (Labs 1–2)

Power Apps reads Excel **tables**, not sheets. Do not rename the tables or their columns after you connect.

| Table | Contents |
|---|---|
| `tblRequests` | One row per request (40 sample rows; the app adds more) |
| `tblEmployees` | Staff directory. `ManagerEmail` is used to route approvals |
| `tblDepartments` | Departments and the Head of Department (HOD) email |
| `tblRequestTypes` | Six request types, SLA in working days, whether an amount is required |
| `tblApprovalLog` | Audit trail written by Power Automate |
| `SharePoint_Schema` sheet | Column design if you already have an authorised SharePoint list |

### `ERMS_Analytics_Dataset.xlsx` (Lab 3)

| Sheet | Contents |
|---|---|
| `Requests_Raw` | 785 rows with **deliberate data-quality issues** for the Power Query exercise |
| `Requests_Clean` | The same data cleaned: 780 rows (answer key) |
| `DimEmployee`, `DimDepartment`, `DimRequestType` | Dimension tables for the star schema |
| `DataQuality_Log` | Every injected issue and the expected fix |
| `Checks` | Expected KPI values computed with Excel formulas |

**Expected results** (whole year 2026, no filters, snapshot date **9 Dec 2026**):

| Total | Approved | Rejected | Pending | Cancelled | Approval rate | Avg processing days | Overdue |
|---|---|---|---|---|---|---|---|
| 780 | 557 | 132 | 58 | 33 | 80.8% | 3.9 | 45 |

Use the fixed snapshot date, not `TODAY()`, so everyone gets the same overdue count.

---

## Business rules (all labs)

- **Level 1 approver:** the requester's manager (`tblEmployees[ManagerEmail]`).
- **Level 2 approver (HOD):** needed when **Amount ≥ RM 5,000** or the request type is **IT Access / Equipment**.
- **Reminders and escalation:** a reminder goes to the approver after **2 working days**. After **3 days** without a decision, the request is escalated to the HOD.
- **Overdue:** a request that is still pending after more working days than its type's SLA.
- **Who writes what:** the app creates requests and cancellations. Only the flow changes status, records decisions and writes the audit log.

---

## Course outline

| Day | Module | Lab |
|---|---|---|
| 1 | 1. From Microsoft 365 to Power Platform | Knowledge check |
| 1 | 2. Business applications with Power Apps | Lab 1: ERMS canvas app |
| 1 | 3. Advanced Power Automate | Lab 2: multi-level approval workflow |
| 2 | 4. Power BI for business analytics | Lab 3: management dashboard |
| 2 | 5. AI-assisted low-code development | Lab 4: prompt library |
| 2 | 6. Integrated capstone project | End-to-end demo |

---

## Licensing notes

These notes were checked against Microsoft Learn in December 2026. Licensing changes often, so confirm with your administrator before you build anything for production.

| Capability | Standard Microsoft 365 | If you don't have it |
|---|---|---|
| Canvas apps and cloud flows with standard connectors | Included | – |
| Premium or custom connectors, Dataverse, AI Builder | Not included | Not used in this course |
| Power BI Desktop | Free | – |
| Sharing Power BI reports with colleagues | Needs Pro or Premium Per User (viewers too), unless the workspace is on Premium / Fabric F64+ capacity | Use My workspace, share the PBIX file, or export to PDF |
| Microsoft 365 Copilot Chat | Included on eligible business plans (grounded on the web and on files you upload) | Any AI tool your organisation approves |

### Why Excel is only the training fallback

- The connector can lock the file for several minutes, and Microsoft advises against several people writing to it at once.
- Excel queries are **not delegable** in Power Apps, so only the first 500 to 2,000 rows are evaluated.
- Files are limited to 25 MB.
- Permissions apply to the whole file, not to individual rows.

For real use, move the data to an **existing SharePoint list** (see the `SharePoint_Schema` sheet).

---

## Notes

- NovaTrade Sdn Bhd and every person, email and figure in this repository are **fictional** and were made for training.
- Do not put real employee or customer data into the datasets or into AI prompts.
- The slide deck, participant workbook and trainer guide are given to participants during the course.

---

**Trainer:** Fakhrul Syahmi · Data Scientist & Data Analytics Consultant · HRD Corp Certified Trainer
**Contact:** mufasyahcons@gmail.com

© 2026 Mufasyah Consultant. All rights reserved. You may use these files for your own learning. Do not republish or resell the course materials without permission.
