-- dial.nvim defines no key mappings of its own, so map <C-a>/<C-x> explicitly;
-- the plugin is loaded on first use.
local function dial(direction, mode)
  return function()
    require("dial.map").manipulate(direction, mode)
  end
end

return {
  "monaqa/dial.nvim",
  keys = {
    { "<C-a>",  dial("increment", "normal"),  desc = "Increment" },
    { "<C-x>",  dial("decrement", "normal"),  desc = "Decrement" },
    { "g<C-a>", dial("increment", "gnormal"), desc = "Increment (additive)" },
    { "g<C-x>", dial("decrement", "gnormal"), desc = "Decrement (additive)" },
    { "<C-a>",  dial("increment", "visual"),  mode = "x",                   desc = "Increment" },
    { "<C-x>",  dial("decrement", "visual"),  mode = "x",                   desc = "Decrement" },
    { "g<C-a>", dial("increment", "gvisual"), mode = "x",                   desc = "Increment (additive)" },
    { "g<C-x>", dial("decrement", "gvisual"), mode = "x",                   desc = "Decrement (additive)" },
  },
}
