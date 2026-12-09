# Lab 1 – Power Fx formulas (ERMS canvas app)

These formulas use classic control properties (`.Text`). If you use **modern** text inputs, change `.Text` to `.Value`.

## App.Formulas (named formulas)

```powerfx
gblUserEmail = Lower(User().Email);
gblMe = LookUp(tblEmployees, Lower(Email) = gblUserEmail);
gblIsManager = !IsBlank(LookUp(tblEmployees, Lower(ManagerEmail) = gblUserEmail));
```

## App.OnStart (load reference tables in parallel)

```powerfx
Concurrent(
    ClearCollect(colTypes, tblRequestTypes),
    ClearCollect(colDepts, tblDepartments)
)
```

## App.StartScreen (supports a deep link `?requestid=REQ-26-0041`)

```powerfx
If(!IsBlank(Param("requestid")), scrDetail, scrHome)
```

## My requests gallery

```powerfx
// ddStatus.Items
["All", "Pending Manager", "Pending HOD", "Approved", "Rejected", "Cancelled"]

// galMyRequests.Items (add a text input named txtSearch first)
SortByColumns(
    Search(
        Filter(
            tblRequests,
            Lower(EmployeeEmail) = gblUserEmail,
            ddStatus.Selected.Value = "All" || Status = ddStatus.Selected.Value
        ),
        txtSearch.Text,
        Title, RequestID
    ),
    "SubmittedDate",
    SortOrder.Descending
)

// lblStatus.Fill (status pill in the gallery template)
Switch(
    ThisItem.Status,
    "Approved", RGBA(16, 124, 16, 1),
    "Rejected", RGBA(196, 49, 75, 1),
    "Cancelled", RGBA(97, 97, 97, 1),
    RGBA(185, 138, 0, 1)
)

// galMyRequests.OnSelect
Navigate(scrDetail, ScreenTransition.Cover, {locRequest: ThisItem})
```

## New request form

```powerfx
// btnNew.OnSelect (home screen)
NewForm(frmRequest);
Navigate(scrNewRequest, ScreenTransition.Fade)

// Amount card Visible: only for types that need an amount
LookUp(colTypes, RequestType = ddType.Selected.RequestType).AmountRequired = "Yes"

// btnSubmit.DisplayMode: enable only when the form is valid
With(
    {
        needsAmt: LookUp(colTypes, RequestType = ddType.Selected.RequestType).AmountRequired = "Yes",
        amt: Value(txtAmount.Text)
    },
    If(
        Len(Trim(txtTitle.Text)) >= 5 &&
        !IsBlank(ddType.Selected) &&
        dteRequired.SelectedDate >= Today() &&
        (!needsAmt || (IsNumeric(txtAmount.Text) && amt > 0)),
        DisplayMode.Edit,
        DisplayMode.Disabled
    )
)

// btnSubmit.OnSelect
SubmitForm(frmRequest)
```

### Default values for hidden cards (unlock each card first)

| Card | Default |
|---|---|
| RequestID | `"REQ-26-" & Text(CountRows(tblRequests) + 1, "0000")` |
| Status | `"Pending Manager"` |
| EmployeeEmail | `gblUserEmail` |
| Department | `gblMe.Department` |
| ManagerEmail | `gblMe.ManagerEmail` |
| SubmittedDate | `Today()` |

> The `CountRows + 1` ID is fine for single-user training only. In production, let the flow assign the ID or use the SharePoint item ID.

```powerfx
// frmRequest.OnSuccess
Set(gblLastRequestID, frmRequest.LastSubmit.RequestID);
// Lab 2: uncomment once the flow is added to the app
// Set(gblFlowResult, ERMSRequestApproval.Run(gblLastRequestID));
Notify("Request " & gblLastRequestID & " submitted", NotificationType.Success);
ResetForm(frmRequest);
Navigate(scrMyRequests)

// frmRequest.OnFailure
Notify("Could not submit: " & frmRequest.Error, NotificationType.Error)
```

## Detail screen

```powerfx
// frmDetail.Item
locRequest

// btnCancel.DisplayMode: only the requester, only while pending
If(locRequest.Status = "Pending Manager" &&
   Lower(locRequest.EmployeeEmail) = gblUserEmail,
   DisplayMode.Edit, DisplayMode.Disabled)

// btnCancel.OnSelect
IfError(
    Patch(tblRequests, locRequest, {Status: "Cancelled"}),
    Notify("Cancel failed: " & FirstError.Message, NotificationType.Error),
    Notify("Request cancelled", NotificationType.Success); Back()
)
```

## Approvals screen (managers only)

```powerfx
// btnApprovals.Visible (home screen)
gblIsManager

// galApprovals.Items
Filter(
    tblRequests,
    Status = "Pending Manager",
    Lower(ManagerEmail) = gblUserEmail
)
```
