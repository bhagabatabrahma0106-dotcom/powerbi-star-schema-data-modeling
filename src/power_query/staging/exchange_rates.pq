// Staging query (not loaded to the model): exchange_rates
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "exchange_rates", Kind = "Sheet"]}[Data],
  #"Promoted headers" = Table.PromoteHeaders(#"Navigation 1", [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"Currency", type text}, {"Rate", type number}, {"Date", type date}}, "en-US"),
  #"Renamed columns" = Table.RenameColumns(#"Changed column type", {{"Currency", "currency"}, {"Rate", "rate"}, {"Date", "date"}})
in
  #"Renamed columns"
