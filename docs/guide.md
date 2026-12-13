<!-- SPDX-License-Identifier: Apache-2.0 -->
# Generating a module

Suppose your frontend has already worked out that the line `double x = x + x`
defines a function of one argument. Give the argument a variable pattern,
refer to that variable twice in the body, and put the clause in a module.

Add Aster with `pooka add aster`. Put this in `src/main.pooka` and run `pooka run`.

```pooka
module main

import aster

main() {
  let x = aster.variable(2, "X")
  let body = aster.binary(2, "+", x, x)
  let clause = aster.clause(2, [aster.pattern_variable(2, "X")], [], [body])
  let program = aster.empty_module("arithmetic")
    .with_source("arithmetic.example")
    .with_export("double", 1)
    .with_function(aster.Function("double", 1, 2, [clause]))

  let assert Ok(forms) = aster.render(program)
  echo forms
  let assert Ok(_) = aster.compile(program)
}
```

The function form printed by the program contains this clause.

```erlang
{function,2,double,1,
 [{clause,2,[{var,2,'X'}],[],
   [{op,2,'+',{var,2,'X'},{var,2,'X'}}]}]}.
```

Use `render` to inspect consultable Erlang terms, `encode` to pass the same
forms across an ETF boundary, or `compile` to get BEAM bytes and compiler
warnings. Keep the original line numbers and source path so OTP can point
back to the code your users wrote. A guard list is a list of alternatives,
each containing the tests that must all succeed.

Keep the set of generated module, variable, and atom names bounded. OTP
interns these names as atoms, so long-lived services should use controlled
names when compiling input.
