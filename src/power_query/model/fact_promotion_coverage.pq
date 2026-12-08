// Model table query: fact_promotion_coverage
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = campaign_skus,
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Split column by delimiter" = Table.ExpandListColumn(Table.TransformColumns(#"Promoted headers", {{"PromotedSKUs", Splitter.SplitTextByDelimiter(","), let itemType = (type nullable text) meta [Serialized.Text = true] in type {itemType}}}), "PromotedSKUs"),
  #"Trimmed text" = Table.TransformColumns(#"Split column by delimiter", {{"PromotedSKUs", each Text.Trim(_), type nullable text}}),
  #"Merged queries" = Table.NestedJoin(#"Trimmed text", {"CampaignName"}, dim_campaign, {"campaign_name"}, "dim_campaign", JoinKind.LeftOuter),
  #"Expanded dim_campaign" = Table.ExpandTableColumn(#"Merged queries", "dim_campaign", {"campaign_key"}, {"campaign_key"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded dim_campaign", {"PromotedSKUs"}, dim_product, {"product_code"}, "dim_product", JoinKind.LeftOuter),
  #"Expanded dim_product" = Table.ExpandTableColumn(#"Merged queries 1", "dim_product", {"product_key"}, {"product_key"}),
  #"Reordered columns" = Table.ReorderColumns(#"Expanded dim_product", {"campaign_key", "product_key", "CampaignName", "PromotedSKUs"}),
  #"Removed columns" = Table.RemoveColumns(#"Reordered columns", {"CampaignName", "PromotedSKUs"})
in
  #"Removed columns"
