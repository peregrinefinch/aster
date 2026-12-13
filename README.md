<!-- SPDX-License-Identifier: Apache-2.0 -->
# Aster

[![Package Version](https://img.shields.io/hexpm/v/aster?style=for-the-badge&color=75618E)](https://hex.pm/packages/aster)
[![Hex Docs](https://img.shields.io/website?url=https%3A%2F%2Faster.hexdocs.pm%2F&style=for-the-badge&label=hex&up_message=docs&up_color=FF891F&down_message=not%20found&down_color=lightgrey)](https://aster.hexdocs.pm/)
[![Tests](https://img.shields.io/github/actions/workflow/status/peregrinefinch/aster/test.yml?branch=main&style=for-the-badge&label=tests)](https://github.com/peregrinefinch/aster/actions/workflows/test.yml)

Build Erlang abstract forms in Pooka and hand them straight to the BEAM compiler. [Documentation](https://aster.hexdocs.pm/)

## Installation

```sh
pooka add aster
```

```pooka
module main

import aster

main() {
  let body = aster.clause(2, [], [], [aster.integer(2, 42)])
  let program = aster.empty_module("answer")
    .with_export("value", 0)
    .with_function(aster.Function("value", 0, 2, [body]))

  let assert Ok(_) = aster.compile(program)
}
```

## Licence

Apache 2.0. See [LICENSE](LICENSE).
