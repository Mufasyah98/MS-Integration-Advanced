# Lab 2 – Power Automate expressions

Rename each action **before** you use its outputs. Spaces in action names become underscores, so the action `Get request row` is referenced as `outputs('Get_request_row')`.

On every Excel action, set **DateTime Format = ISO 8601** so dates arrive as dates, not serial numbers.

## Approval flow (Power Apps (V2) trigger, input `RequestID`)

```text
// NeedsHOD (Compose): amount >= RM 5,000 or IT access
or(
  greaterOrEquals(float(coalesce(outputs('Get_request_row')?['body/Amount'], 0)), 5000),
  equals(outputs('Get_request_row')?['body/RequestType'], 'IT Access / Equipment')
)

// L1 approval: Assigned to
outputs('Get_request_row')?['body/ManagerEmail']

// L1 approval: Title
concat('Request ', triggerBody()?['text'], ': ', outputs('Get_request_row')?['body/Title'])

// Condition: outcome
body('L1_approval')?['outcome']            // Approve | Reject

// Approver comments (blank-safe)
coalesce(first(body('L1_approval')?['responses'])?['comments'], '-')

// Decision date in Malaysia time
convertTimeZone(utcNow(), 'UTC', 'Singapore Standard Time', 'yyyy-MM-dd')

// Email subject
concat('[ERMS] ', triggerBody()?['text'], ' ', body('L1_approval')?['outcome'])
```

Approval timeout: L1 approval > **Settings > Timeout** = `P3D` (3 days). Add an escalation branch with **Run after: has timed out**.

## Error handling (Try / Catch)

- Put the main actions in Scope **Try**.
- Add Scope **Catch** with **Run after: has failed, has timed out**.
- In Catch, add **Filter array** with From = `result('Try')`.
- End Catch with **Terminate (Failed)**.

```text
// Filter array condition (advanced mode)
@equals(item()?['status'], 'Failed')

// Error message for the owner email
first(body('Filter_array'))?['error']?['message']

// Link to this run
concat('https://make.powerautomate.com/environments/',
  workflow()?['tags']?['environmentName'], '/flows/',
  workflow()?['name'], '/runs/', workflow()?['run']?['name'])
```

## Scheduled reminder flow (stretch)

Recurrence: weekdays at 08:00, time zone **(UTC+08:00) Kuala Lumpur, Singapore**.

```text
// Filter array "Needs reminder": pending for 2+ days
@and(
  startsWith(item()?['Status'], 'Pending'),
  greaterOrEquals(div(sub(ticks(utcNow()), ticks(item()?['SubmittedDate'])), 864000000000), 2)
)

// Current approver
if(equals(item()?['CurrentLevel'], 'HOD'), item()?['HODEmail'], item()?['ManagerEmail'])

// Escalate when past 3 days (inside Apply to each "Each_reminder")
greater(div(sub(ticks(utcNow()), ticks(items('Each_reminder')?['SubmittedDate'])), 864000000000), 3)
```

## Calling the flow from the app

```powerfx
// Flow side: Respond to a PowerApp or flow -> Text output "status" = Submitted
// App side (frmRequest.OnSuccess)
Set(gblFlowResult, ERMSRequestApproval.Run(frmRequest.LastSubmit.RequestID));
Notify(gblFlowResult.status, NotificationType.Success)
```

If you change the flow's inputs, remove the flow from the app's Power Automate pane and add it again.
