// Model table query: dim_campaign
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = CAMPAIGN_LOG,
  #"Removed columns" = Table.RemoveColumns(Source, {"Date", "Impressions", "Clicks", "Spend"}),
  #"Removed duplicates" = Table.Distinct(#"Removed columns", {"CampaignName", "Channel", "StartDate", "EndDate", "Budget"}),
  #"Added index" = Table.AddIndexColumn(#"Removed duplicates", "Index", 1, 1, Int64.Type),
  #"Reordered columns" = Table.ReorderColumns(#"Added index", {"Index", "CampaignName", "Channel", "StartDate", "EndDate", "Budget"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Index", "campaign_key"}, {"CampaignName", "campaign_name"}, {"Channel", "channel"}, {"StartDate", "start_date"}, {"EndDate", "end_date"}, {"Budget", "budget"}})
in
  #"Renamed columns"
