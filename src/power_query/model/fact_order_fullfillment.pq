// Model table query: fact_order_fullfillment
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = orders,
  #"Removed columns" = Table.RemoveColumns(Source, {"CustomerCity", "RegionName", "ShipToCity", "BillToCity", "OrderChannel", "Status", "Priority"}),
  #"Merged queries" = Table.NestedJoin(#"Removed columns", {"OrderID"}, shipments, {"OrderID"}, "shipments", JoinKind.LeftOuter),
  #"Expanded shipments" = Table.ExpandTableColumn(#"Merged queries", "shipments", {"ShipMode", "ShipDate", "DeliveryDate"}, {"ShipMode", "ShipDate", "DeliveryDate"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded shipments", {"OrderID"}, INVOICES, {"OrderID"}, "INVOICES", JoinKind.LeftOuter),
  #"Expanded INVOICES" = Table.ExpandTableColumn(#"Merged queries 1", "INVOICES", {"InvoiceID", "InvoiceDate"}, {"InvoiceID", "InvoiceDate"}),
  #"Merged queries 2" = Table.NestedJoin(#"Expanded INVOICES", {"InvoiceID"}, payments, {"InvoiceID"}, "payments", JoinKind.LeftOuter),
  #"Expanded payments" = Table.ExpandTableColumn(#"Merged queries 2", "payments", {"PayDate"}, {"PayDate"}),
  #"Removed columns 1" = Table.RemoveColumns(#"Expanded payments", {"InvoiceID"}),
  #"Reordered columns" = Table.ReorderColumns(#"Removed columns 1", {"OrderID", "CustomerName", "OrderDate", "ShipMode", "ShipDate", "DeliveryDate", "InvoiceDate", "PayDate", "OrderTotal"}),
  #"Removed columns 2" = Table.RemoveColumns(#"Reordered columns", {"ShipMode"}),
  #"Merged queries 3" = Table.NestedJoin(#"Removed columns 2", {"CustomerName"}, dim_customer, {"customer_name"}, "dim_customer", JoinKind.LeftOuter),
  #"Expanded dim_customer" = Table.ExpandTableColumn(#"Merged queries 3", "dim_customer", {"customer_id"}, {"customer_id"}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Expanded dim_customer", {"OrderID", "customer_id", "CustomerName", "OrderDate", "ShipDate", "DeliveryDate", "InvoiceDate", "PayDate", "OrderTotal"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns 1", {{"OrderID", "order_id"}, {"CustomerName", "customer_name"}, {"OrderDate", "order_details"}, {"ShipDate", "ship_date"}, {"DeliveryDate", "delivery_date"}, {"InvoiceDate", "invoive_date"}, {"PayDate", "pay_date"}, {"OrderTotal", "order_total"}}),
  #"Merged queries 4" = Table.NestedJoin(#"Renamed columns", {"order_id"}, fact_sales, {"order_id"}, "fact_sales", JoinKind.LeftOuter),
  #"Expanded fact_sales" = Table.ExpandTableColumn(#"Merged queries 4", "fact_sales", {"order_date"}, {"order_date"}),
  #"Reordered columns 2" = Table.ReorderColumns(#"Expanded fact_sales", {"order_id", "customer_id", "customer_name", "order_details", "order_date", "ship_date", "delivery_date", "invoive_date", "pay_date", "order_total"})
in
  #"Reordered columns 2"
