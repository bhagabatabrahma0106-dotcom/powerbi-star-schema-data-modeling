// Model table query: dim_customer
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = CUST_MASTER,
  #"Filtered rows" = Table.SelectRows(Source, each ([CustomerID] <> 9999)),
  #"Merged queries" = Table.NestedJoin(#"Filtered rows", {"CustomerID"}, customer_contacts, {"CustomerID"}, "customer_contacts", JoinKind.LeftOuter),
  #"Expanded customer_contacts" = Table.ExpandTableColumn(#"Merged queries", "customer_contacts", {"ContactName", "Email", "IsPrimary"}, {"ContactName", "Email", "IsPrimary"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded customer_contacts", {"CustomerID"}, user_details, {"UserID"}, "user_details", JoinKind.LeftOuter),
  #"Expanded user_details" = Table.ExpandTableColumn(#"Merged queries 1", "user_details", {"CreditLimit", "Phone"}, {"CreditLimit", "Phone"}),
  #"Merged queries 2" = Table.NestedJoin(#"Expanded user_details", {"AddressID"}, Address, {"AddressID"}, "Address", JoinKind.LeftOuter),
  #"Expanded Address" = Table.ExpandTableColumn(#"Merged queries 2", "Address", {"Street", "CityName"}, {"Street", "CityName"}),
  #"Merged queries 3" = Table.NestedJoin(#"Expanded Address", {"CityName"}, cities, {"CityName"}, "cities", JoinKind.LeftOuter),
  #"Expanded cities" = Table.ExpandTableColumn(#"Merged queries 3", "cities", {"RegionName"}, {"RegionName"}),
  #"Removed columns" = Table.RemoveColumns(#"Expanded cities", {"AddressID", "hash_key", "source_id", "IsPrimary"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"CustomerID", "customer_id"}, {"CustomerName", "customer_name"}, {"Segment", "segment"}, {"AccountManager", "account_manager"}, {"PaymentTerms", "payment_terms"}, {"ContactName", "contact_name"}, {"Email", "contact_email"}, {"CreditLimit", "credit_limit"}, {"Phone", "phone"}, {"Street", "street"}, {"CityName", "city"}, {"RegionName", "region"}})
in
  #"Renamed columns"
