local util = require("genvdoc.util")
local plugin_name = vim.env.PLUGIN_NAME
local full_plugin_name = plugin_name .. ".nvim"

local example_target
local example_target_path = "./lua/gettest/test/example.lua"
do
  local f = io.open(example_target_path, "r")
  assert(f)
  example_target = f:read("a")
end

local example_path = ("./spec/lua/%s/example.lua"):format(plugin_name)

local example_output = vim.api.nvim_exec2("luafile " .. example_path, { output = true }).output

local tool_names_text
do
  local tool_names = vim
    .iter(require("gettest.core.tool").all_names())
    :map(function(name)
      return ("- %s"):format(name)
    end)
    :totable()
  tool_names_text = table.concat(tool_names, "\n")
end

local default_tools_text
do
  local default_tools = require("gettest.core.tool").default_tools
  local filetypes = vim.tbl_keys(default_tools)
  table.sort(filetypes)
  local lines = {
    "When {tool_name} is omitted, the tool is looked up from the target filetype.",
    "A tool that is not in this table has to be chosen with {tool_name}.",
    "",
  }
  for _, filetype in ipairs(filetypes) do
    table.insert(lines, ("- %s: %s"):format(filetype, default_tools[filetype]))
  end
  default_tools_text = table.concat(lines, "\n")
end

local queries_text = [[
- cargo_test: a module whose name starts with `test`, and a function with an
  attribute whose name starts with `test`
- deno_test: `Deno.test(...)`
- go_test: a function whose name starts with `Test`, and
  `Run("name", func(t *testing.T) {...})`
- jest: `describe`, `suite`, `it` and `test` calls
- lua_busted: `describe` and `it` calls
- moon_test: a `test_definition`
- playwright: a `test` call, and `test.describe|skip|only|step|fixme|fail` calls]]

local notes_text = [[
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
  to be passed explicitly.]]

require("genvdoc").generate(full_plugin_name, {
  source = { patterns = { ("lua/%s/init.lua"):format(plugin_name) } },
  chapters = {
    {
      name = function(group)
        return "Lua module: " .. group
      end,
      group = function(node)
        if node.declaration == nil or node.declaration.type ~= "function" then
          return nil
        end
        return node.declaration.module
      end,
    },
    {
      name = "STRUCTURE",
      group = function(node)
        if node.declaration == nil or not vim.tbl_contains({ "class", "alias" }, node.declaration.type) then
          return nil
        end
        return "STRUCTURE"
      end,
    },
    {
      name = "SUPPORTED TOOLS",
      body = function()
        return tool_names_text
      end,
    },
    {
      name = "FILE TYPE DETECTION",
      body = function()
        return default_tools_text
      end,
    },
    {
      name = "RECOGNIZED TEST NAMES",
      body = function()
        return queries_text
      end,
    },
    {
      name = "NOTES",
      body = function()
        return notes_text
      end,
    },
    {
      name = "EXAMPLES",
      body = function()
        local target = util.help_code_block_from_file(example_target_path, { language = "lua" })
        local usage = util.help_code_block_from_file(example_path, { language = "lua" })
        return ([[
test file
%s

usage
%s

output
%s]]):format(target, usage, util.help_code_block(example_output))
      end,
    },
  },
})

local gen_readme = function()
  local exmaple = util.read_all(example_path)

  local content = ([[
# %s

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

%s

## File type detection

%s

## Recognized test names

%s

## Notes

%s

## Example

### test file

```lua
%s```

### usage

```lua
%s```

### output

```
%s
```]]):format(
    full_plugin_name,
    tool_names_text,
    default_tools_text,
    queries_text,
    notes_text,
    example_target,
    exmaple,
    example_output
  )

  util.write("README.md", content)
end
gen_readme()
