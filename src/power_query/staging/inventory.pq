// Staging query (not loaded to the model): inventory
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "inventory", Kind = "Sheet"]}[Data],
  #"Changed column type" = Table.TransformColumnTypes(#"Navigation 1", {{"Column1", type text}}, "en-US"),
  #"Promoted headers" = Table.PromoteHeaders(#"Changed column type", [PromoteAllScalars = true]),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Promoted headers", {{"2025-01", Int64.Type}, {"2025-02", Int64.Type}, {"2025-03", Int64.Type}, {"2025-04", Int64.Type}, {"2025-05", Int64.Type}, {"2025-06", Int64.Type}, {"2025-07", Int64.Type}, {"2025-08", Int64.Type}, {"2025-09", Int64.Type}, {"2025-10", Int64.Type}, {"2025-11", Int64.Type}, {"2025-12", Int64.Type}}, "en-US"),
  #"Unpivoted columns" = Table.UnpivotOtherColumns(#"Changed column type 1", {"ProductName"}, "Attribute", "Value"),
  #"Changed column type 2" = Table.TransformColumnTypes(#"Unpivoted columns", {{"Attribute", type date}}),
  #"Merged queries" = Table.NestedJoin(#"Changed column type 2", {"ProductName"}, dim_product, {"product_name"}, "dim_product", JoinKind.LeftOuter),
  #"Expanded dim_product" = Table.ExpandTableColumn(#"Merged queries", "dim_product", {"product_key"}, {"product_key"}),
  #"Reordered columns" = Table.ReorderColumns(#"Expanded dim_product", {"product_key", "ProductName", "Attribute", "Value"}),
  #"Removed columns" = Table.RemoveColumns(#"Reordered columns", {"ProductName"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"Attribute", "month_date"}, {"Value", "units"}})
in
  #"Renamed columns"
