# gettest.nvim

This plugin provides functions to get test structures.

## Requirements

- Neovim (uses `vim.iter` and `vim.treesitter`)
- nvim-treesitter (parser must be in the runtimepath)

## Installation

No `setup()` and no user commands: the plugin is a Lua API.

```lua
-- lazy.nvim
{
  "notomo/gettest.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
}
```

The tree-sitter parser for each language has to be installed
(for example with `:TSInstall lua`).

## Supported tools

- cargo_test
- deno_test
- go_test
- jest
- lua_busted
- moon_test
- playwright

## File type detection

When {tool_name} is omitted, the tool is looked up from the target filetype.
A tool that is not in this table has to be chosen with {tool_name}.

- go: go_test
- javascript: jest
- lua: lua_busted
- moonbit: moon_test
- rust: cargo_test
- typescript: jest
- typescriptreact: jest

## Recognized test names

- cargo_test: a module whose name starts with `test`, and a function with an
  attribute whose name starts with `test`
- deno_test: `Deno.test(...)`
- go_test: a function whose name starts with `Test`, and
  `Run("name", func(t *testing.T) {...})`
- jest: `describe`, `suite`, `it` and `test` calls
- lua_busted: `describe` and `it` calls
- moon_test: a `test_definition`
- playwright: a `test` call, and `test.describe|skip|only|step|fixme|fail` calls

## Notes

- The plugin defines no user commands and no setup() function. It is a Lua API.
- gettest.nodes() returns two values: the test nodes and the information used to
  get them. It raises an error when the tool, {tool_name} or {scope} cannot be
  resolved.
- {full_name} is built by the tool, so its separator depends on the tool.
  cargo_test also prefixes the path from Cargo.toml.
- {scope} defaults to "all". {target.row} is used only by "smallest_ancestor" and
  "largest_ancestor", and defaults to 1.
- Tests are collected with a tree-sitter query, so the parser for the tool
  language must be in the runtimepath.
- When {tool_name} is empty, the tool is looked up from the target filetype
  (see |gettest.nvim-FILE-TYPE-DETECTION|). A tool that is not in that table has
  to be passed explicitly.

## Example

### test file

```lua
---@diagnostic disable: undefined-field
describe("test1", function()
  it("1-1", function()
    assert.equal(2, 1 + 1)
  end)
  it("1-2", function()
    assert.equal(2, 1 + 1)
  end)
end)

describe("test2", function()
  it("2-1", function()
    assert.equal(2, 1 + 1)
  end)
end)
```

### usage

```lua
local tests = require("gettest").nodes({
  target = {
    path = "./lua/gettest/test/example.lua",
    -- or
    -- bufnr = bufnr
  },
})
print(vim.inspect(tests))
```

### output

```
{ {
    children = { {
        children = {},
        full_name = "test1 1-1",
        name = "1-1",
        name_nodes = { <userdata 1>, <userdata 2> },
        scope_node = <userdata 3>
      }, {
        children = {},
        full_name = "test1 1-2",
        name = "1-2",
        name_nodes = { <userdata 1>, <userdata 4> },
        scope_node = <userdata 5>
      } },
    full_name = "test1",
    name = "test1",
    name_nodes = { <userdata 1> },
    scope_node = <userdata 6>
  }, {
    children = { {
        children = {},
        full_name = "test2 2-1",
        name = "2-1",
        name_nodes = { <userdata 7>, <userdata 8> },
        scope_node = <userdata 9>
      } },
    full_name = "test2",
    name = "test2",
    name_nodes = { <userdata 7> },
    scope_node = <userdata 10>
  } }
```