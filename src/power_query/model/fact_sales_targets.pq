// Model table query: fact_sales_targets
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = sales_targets,
  #"Renamed columns" = Table.RenameColumns(Source, {{"Period", "date"}, {"TargetRevenue", "total_revenue"}})
in
  #"Renamed columns"
