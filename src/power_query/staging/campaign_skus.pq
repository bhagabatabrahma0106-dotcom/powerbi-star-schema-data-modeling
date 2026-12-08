// Staging query (not loaded to the model): campaign_skus
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "campaign_skus", Kind = "Sheet"]}[Data],
  #"Changed column type" = Table.TransformColumnTypes(#"Navigation 1", {{"Column1", type text}, {"Column2", type text}}, "en-US")
in
  #"Changed column type"
