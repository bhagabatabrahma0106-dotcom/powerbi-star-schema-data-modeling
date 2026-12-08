// Staging query (not loaded to the model): order_line_items
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "order_line_items", Kind = "Sheet"]}[Data],
  #"Promoted headers" = Table.PromoteHeaders(#"Navigation 1", [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"LineID", type text}, {"OrderID", type text}, {"ProductName", type text}, {"Quantity", Int64.Type}, {"UnitPrice", type number}, {"UnitCost", type number}, {"DiscountPct", type number}, {"LineTotal", type number}}, "en-US")
in
  #"Changed column type"
