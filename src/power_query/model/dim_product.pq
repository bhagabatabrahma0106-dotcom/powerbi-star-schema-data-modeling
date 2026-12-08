// Model table query: dim_product
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = products,
  #"Filtered rows" = Table.SelectRows(Source, each ([ProductCode] <> "ELE-901" and [ProductCode] <> "HOM-902" and [ProductCode] <> "ZZZ-000")),
  #"Merged queries" = Table.NestedJoin(#"Filtered rows", {"SubcategoryName"}, subcategories, {"subcategory"}, "subcategories", JoinKind.LeftOuter),
  #"Expanded subcategories" = Table.ExpandTableColumn(#"Merged queries", "subcategories", {"category"}, {"category"}),
  #"Added index" = Table.AddIndexColumn(#"Expanded subcategories", "Index", 1, 1, Int64.Type),
  #"Renamed columns" = Table.RenameColumns(#"Added index", {{"Index", "product_key"}}),
  #"Reordered columns" = Table.ReorderColumns(#"Renamed columns", {"product_key", "ProductCode", "ProductName", "Brand", "category", "SubcategoryName", "UnitPrice", "PrimarySupplier", "ProductDescription", "hash_key", "source_id"}),
  #"Removed columns" = Table.RemoveColumns(#"Reordered columns", {"ProductDescription", "hash_key", "source_id"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Removed columns", {{"ProductCode", "product_code"}, {"ProductName", "product_name"}, {"Brand", "brand"}, {"SubcategoryName", "subcategory"}, {"UnitPrice", "unit_price"}, {"PrimarySupplier", "primary_supplier"}}),
  #"Capitalized each word" = Table.TransformColumns(#"Renamed columns 1", {{"category", each Text.Proper(_), type nullable text}})
in
  #"Capitalized each word"
