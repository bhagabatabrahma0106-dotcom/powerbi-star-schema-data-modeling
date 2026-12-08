// Model table query: fact_sales
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = order_line_items,
  #"Merged queries" = Table.NestedJoin(Source, {"OrderID"}, orders, {"OrderID"}, "orders", JoinKind.LeftOuter),
  #"Expanded orders" = Table.ExpandTableColumn(#"Merged queries", "orders", {"CustomerName", "CustomerCity", "RegionName", "ShipToCity", "BillToCity", "OrderDate", "OrderChannel", "Status", "Priority", "OrderTotal"}, {"CustomerName", "CustomerCity", "RegionName", "ShipToCity", "BillToCity", "OrderDate", "OrderChannel", "Status", "Priority", "OrderTotal"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded orders", {"CustomerName"}, dim_customer, {"customer_name"}, "dim_customer", JoinKind.LeftOuter),
  #"Expanded dim_customer" = Table.ExpandTableColumn(#"Merged queries 1", "dim_customer", {"customer_id"}, {"customer_id"}),
  #"Reordered columns" = Table.ReorderColumns(#"Expanded dim_customer", {"LineID", "OrderID", "customer_id", "ProductName", "Quantity", "UnitPrice", "UnitCost", "DiscountPct", "LineTotal", "CustomerName", "CustomerCity", "RegionName", "ShipToCity", "BillToCity", "OrderDate", "OrderChannel", "Status", "Priority", "OrderTotal"}),
  #"Merged queries 2" = Table.NestedJoin(#"Reordered columns", {"ProductName"}, dim_product, {"product_name"}, "dim_product", JoinKind.LeftOuter),
  #"Merged queries 3" = Table.NestedJoin(#"Merged queries 2", {"OrderChannel", "Status", "Priority"}, dim_orders_flags, {"channel_code", "status", "priority"}, "dim_orders_flags", JoinKind.LeftOuter),
  #"Expanded dim_product" = Table.ExpandTableColumn(#"Merged queries 3", "dim_product", {"product_key"}, {"product_key"}),
  #"Expanded dim_orders_flags" = Table.ExpandTableColumn(#"Expanded dim_product", "dim_orders_flags", {"fags_key"}, {"fags_key"}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Expanded dim_orders_flags", {"LineID", "OrderID", "customer_id", "product_key", "fags_key", "ProductName", "Quantity", "UnitPrice", "UnitCost", "DiscountPct", "LineTotal", "CustomerName", "CustomerCity", "RegionName", "ShipToCity", "BillToCity", "OrderDate", "OrderChannel", "Status", "Priority", "OrderTotal"}),
  #"Removed columns" = Table.RemoveColumns(#"Reordered columns 1", {"ProductName", "CustomerCity", "RegionName", "CustomerName"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"LineID", "line_id"}, {"OrderID", "order_id"}, {"Quantity", "quantity"}, {"UnitPrice", "unitprice"}, {"UnitCost", "unitcost"}, {"DiscountPct", "discount_pct"}, {"LineTotal", "line_total"}, {"OrderDate", "order_date"}, {"OrderChannel", "order_channel"}, {"Status", "status"}, {"Priority", "priority"}, {"OrderTotal", "order_total"}}),
  #"Removed columns 1" = Table.RemoveColumns(#"Renamed columns", {"order_channel", "status", "priority"}),
  #"Reordered columns 2" = Table.ReorderColumns(#"Removed columns 1", {"line_id", "order_id", "customer_id", "product_key", "fags_key", "ShipToCity", "BillToCity", "order_date", "quantity", "unitprice", "unitcost", "discount_pct", "line_total", "order_total"}),
  #"Removed columns 2" = Table.RemoveColumns(#"Reordered columns 2", {"order_total"}),
  #"Merged queries 4" = Table.NestedJoin(#"Removed columns 2", {"ShipToCity"}, dim_geo, {"city"}, "dim_geo", JoinKind.LeftOuter),
  #"Expanded dim_geo" = Table.ExpandTableColumn(#"Merged queries 4", "dim_geo", {"geo_key"}, {"geo_key"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Expanded dim_geo", {{"geo_key", "ship_to_city_key"}}),
  #"Merged queries 5" = Table.NestedJoin(#"Renamed columns 1", {"BillToCity"}, dim_geo, {"city"}, "dim_geo", JoinKind.LeftOuter),
  #"Expanded dim_geo 1" = Table.ExpandTableColumn(#"Merged queries 5", "dim_geo", {"geo_key"}, {"geo_key"}),
  #"Renamed columns 2" = Table.RenameColumns(#"Expanded dim_geo 1", {{"geo_key", "bill_to_geo_key"}}),
  #"Reordered columns 3" = Table.ReorderColumns(#"Renamed columns 2", {"line_id", "order_id", "customer_id", "product_key", "fags_key", "ship_to_city_key", "bill_to_geo_key", "ShipToCity", "BillToCity", "order_date", "quantity", "unitprice", "unitcost", "discount_pct", "line_total"}),
  #"Removed columns 3" = Table.RemoveColumns(#"Reordered columns 3", {"ShipToCity", "BillToCity"})
in
  #"Removed columns 3"
