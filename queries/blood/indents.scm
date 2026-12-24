; Adapted for nvim-treesitter (upstream tree-sitter-blood uses Zed's @indent/@outdent names).

[
  (block)
  (brace_list)
  (parameters)
  (type_parameters)
  (type_arguments)
  (list_expr)
  (match_expr)
  (try_expr)
  (catch_expr)
  (race_expr)
  (construct_expr)
  (struct_item)
  (enum_item)
  (trait_item)
  (impl_item)
  (service_item)
  (layer_item)
  (tuple_expr)
  (closure)
  (call_expr)
] @indent.begin

[
  "}"
  "]"
  ")"
] @indent.branch @indent.end

; Items carry their attributes (`@derive(..)`) inside the node, so the line
; after an attribute would otherwise be indented as if it were a body line.
(struct_item (visibility) @indent.branch)
(struct_item "struct" @indent.branch)
(enum_item (visibility) @indent.branch)
(enum_item "enum" @indent.branch)
(trait_item (visibility) @indent.branch)
(impl_item (visibility) @indent.branch)
