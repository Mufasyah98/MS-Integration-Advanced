// Power Query M - cleaned FactRequests query (Lab 3)
// Create a Text parameter FileUrl = the OneDrive/SharePoint URL of ERMS_Analytics_Dataset.xlsx
// (Excel desktop > File > Info > Copy path, then remove "?web=1").
// Expected result: 780 rows.
let
    Source = Excel.Workbook(Web.Contents(FileUrl), null, true),
    Raw = Source{[Item = "Requests_Raw", Kind = "Table"]}[Data],
    #"Trimmed text" = Table.TransformColumns(Raw, {
        {"Department", each Text.Proper(Text.Trim(_)), type text},
        {"RequestType", each Text.Trim(_), type text}}),
    #"Fixed type names" = Table.ReplaceValue(
        Table.ReplaceValue(#"Trimmed text", "Expense claim", "Expense Claim",
            Replacer.ReplaceValue, {"RequestType"}),
        "Leave application", "Leave Application",
        Replacer.ReplaceValue, {"RequestType"}),
    #"Clean amount" = Table.TransformColumns(#"Fixed type names", {
        {"Amount", each if _ = null then null
            else Number.From(Text.Replace(Text.From(_), " MYR", ""), "en-US"),
         type nullable number}}),
    #"Default priority" = Table.ReplaceValue(#"Clean amount", null, "Normal",
        Replacer.ReplaceValue, {"Priority"}),
    #"Removed duplicates" = Table.Distinct(#"Default priority", {"RequestID"}),
    #"Typed" = Table.TransformColumnTypes(#"Removed duplicates", {
        {"SubmittedDate", type date}, {"RequiredByDate", type date},
        {"L1DecisionDate", type date}, {"L2DecisionDate", type date},
        {"FinalDecisionDate", type date}})
in
    #"Typed"
