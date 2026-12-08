// Model table query: dim_orders_flags
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = orders,
  #"Removed columns" = Table.RemoveColumns(Source, {"OrderID", "CustomerName", "CustomerCity", "RegionName", "ShipToCity", "BillToCity", "OrderDate", "OrderTotal"}),
  #"Removed duplicates" = Table.Distinct(#"Removed columns", {"OrderChannel", "Status", "Priority"}),
  #"Added index" = Table.AddIndexColumn(#"Removed duplicates", "Index", 1, 1, Int64.Type),
  #"Reordered columns" = Table.ReorderColumns(#"Added index", {"Index", "OrderChannel", "Status", "Priority"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Index", "fags_key"}}),
  #"Merged queries" = Table.NestedJoin(#"Renamed columns", {"OrderChannel"}, channels, {"channel_code"}, "channels", JoinKind.LeftOuter),
  #"Expanded channels" = Table.ExpandTableColumn(#"Merged queries", "channels", {"channel_name"}, {"channel_name"}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Expanded channels", {"fags_key", "OrderChannel", "channel_name", "Status", "Priority"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Reordered columns 1", {{"Status", "status"}, {"Priority", "priority"}, {"OrderChannel", "channel_code"}})
in
  #"Renamed columns 1"
