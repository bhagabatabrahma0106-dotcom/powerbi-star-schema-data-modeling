// Staging query (not loaded to the model): CAMPAIGN_LOG
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Excel.Workbook(File.Contents("D:\D_Downloads\powerbi-ultimate-course\powerbi-ultimate-course\project_nightmare_datamodel\dataset.xlsx"), null, true),
  #"Navigation 1" = Source{[Item = "CAMPAIGN_LOG", Kind = "Sheet"]}[Data],
  #"Promoted headers" = Table.PromoteHeaders(#"Navigation 1", [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"CampaignName", type text}, {"Channel", type text}, {"StartDate", type date}, {"EndDate", type date}, {"Budget", Int64.Type}, {"Date", type date}, {"Impressions", Int64.Type}, {"Clicks", Int64.Type}, {"Spend", type number}}, "en-US")
in
  #"Changed column type"
