// Staging query (not loaded to the model): orders
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "ORDERS_2025", Kind = "Sheet"]}[Data],
  #"Promoted headers" = Table.PromoteHeaders(#"Navigation 1", [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"OrderID", type text}, {"LegacyRef", type text}, {"CustomerName", type text}, {"CustomerCity", type text}, {"RegionName", type text}, {"ShipToCity", type text}, {"BillToCity", type text}, {"OrderDate", type datetime}, {"OrderChannel", Int64.Type}, {"Status", type text}, {"Priority", type text}, {"OrderTotal", type number}, {"OrderNotes", type text}, {"SourceFile", type text}}, "en-US"),
  #"Appended query" = Table.Combine({#"Changed column type", ORDERS_2026}),
  #"Removed columns" = Table.RemoveColumns(#"Appended query", {"LegacyRef", "SourceFile", "GiftMessage", "OrderNotes"})
in
  #"Removed columns"
