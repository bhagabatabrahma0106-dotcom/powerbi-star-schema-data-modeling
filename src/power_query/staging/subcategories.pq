// Staging query (not loaded to the model): subcategories
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "subcategories", Kind = "Sheet"]}[Data],
  #"Changed column type" = Table.TransformColumnTypes(#"Navigation 1", {{"Column1", type text}}, "en-US"),
  #"Promoted headers" = Table.PromoteHeaders(#"Changed column type", [PromoteAllScalars = true]),
  #"Split column by delimiter" = Table.SplitColumn(#"Promoted headers", "CategorySubcategory", Splitter.SplitTextByDelimiter("|"), {"CategorySubcategory.1", "CategorySubcategory.2"}),
  #"Renamed columns" = Table.RenameColumns(#"Split column by delimiter", {{"CategorySubcategory.1", "category"}, {"CategorySubcategory.2", "subcategory"}}),
  #"Capitalized each word" = Table.TransformColumns(#"Renamed columns", {{"subcategory", each Text.Proper(_), type nullable text}})
in
  #"Capitalized each word"
