// Model table query: fact_campaign_spend
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = CAMPAIGN_LOG,
  #"Merged queries" = Table.NestedJoin(Source, {"CampaignName"}, dim_campaign, {"campaign_name"}, "dim_campaign", JoinKind.LeftOuter),
  #"Expanded dim_campaign" = Table.ExpandTableColumn(#"Merged queries", "dim_campaign", {"campaign_key"}, {"campaign_key"}),
  #"Reordered columns" = Table.ReorderColumns(#"Expanded dim_campaign", {"campaign_key", "CampaignName", "Channel", "StartDate", "EndDate", "Budget", "Date", "Impressions", "Clicks", "Spend"}),
  #"Removed columns" = Table.RemoveColumns(#"Reordered columns", {"CampaignName", "Channel", "StartDate", "EndDate", "Budget"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"Date", "date"}, {"Clicks", "clicks"}, {"Spend", "spend"}})
in
  #"Renamed columns"
