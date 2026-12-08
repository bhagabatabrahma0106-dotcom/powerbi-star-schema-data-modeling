// Staging query (not loaded to the model): channels
// Exported from powerbi/powerbi-star-schema-data-model.pbix (Power Query M, Advanced Editor).
// Source path is the author's local machine - point it at your own copy of dataset.xlsx.

let
  Source = Table.FromRows(Json.Document(Binary.Decompress(Binary.FromText("i45WMjRQUNJR8s/LycxLVQguyS9KVYrViVYyMgCKBqWWJGbmKAQkFpXkpRaBxY1B4uEZ+TmpxYk5UDETkJhbZmpOCkhMKTYWAA==", BinaryEncoding.Base64), Compression.Deflate)), let _t = ((type nullable text) meta [Serialized.Text = true]) in type table [channel_code = _t, channel_name = _t]),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"channel_code", Int64.Type}, {"channel_name", type text}}, "en-US")
in
  #"Changed column type"
