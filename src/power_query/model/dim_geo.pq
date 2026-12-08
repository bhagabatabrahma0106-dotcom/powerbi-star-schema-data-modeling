// Model table query: dim_geo
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = cities,
  #"Removed duplicates" = Table.Distinct(Source, {"CityName"}),
  #"Added index" = Table.AddIndexColumn(#"Removed duplicates", "Index", 1, 1, Int64.Type),
  #"Reordered columns" = Table.ReorderColumns(#"Added index", {"Index", "CityName", "RegionName"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Index", "geo_key"}, {"CityName", "city"}, {"RegionName", "region"}})
in
  #"Renamed columns"
