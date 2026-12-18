# Abstract-form coverage

Aster targets the code-generating forms in the [OTP 29 abstract format reference](https://www.erlang.org/doc/apps/erts/absform.html).
The generated program's minimum OTP version depends on the forms you emit.
Use OTP 29 for multiple-result comprehensions.

| Area | Builders |
| --- | --- |
| Modules | Functions, exports, imports, file and literal attributes, records, specs and callbacks |
| Patterns and expressions | Literals, variables, tuples, lists, maps, records, operators, bitstrings, functions and calls |
| Control flow | Blocks, matches, case, if, maybe, catch, receive and try |
| Comprehensions | List, map and bitstring result forms, filters, ordinary and strict generators, and zip groups |
| Types | Built-in, user and remote types, literals, operators, records, maps, constrained signatures, and opaque declarations |

Use a nested `pattern_tuple` for the exception class, reason, and stacktrace
in a catch clause. A `Clause` also carries the guard alternatives. For a type
union or a range, pass `"union"` or `"range"` and the component types to
`builtin_type`. OTP validates those components when it compiles the module.

Aster generates source line annotations. Column and other annotation metadata,
preprocessor output markers such as EOF, and parser error and warning tuples
are outside this API. Compilation diagnostics are returned by `compile`.

## OTP 29 native records

Use `native_record_declaration` to define a native record and
`export_records` or `import_records` for module visibility. Record
operations accept local or qualified names. Field access, updates, and
patterns also accept `anonymous_record()`. The forms are tested against
OTP's parser and compiler. [Native record reference](https://www.erlang.org/docs/29/system/ref_man_native_records.html)
