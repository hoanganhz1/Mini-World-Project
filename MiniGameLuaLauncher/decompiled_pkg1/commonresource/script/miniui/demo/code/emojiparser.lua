EmojiParser = {}

function EmojiParser:init()
  local tags = {
    "88",
    "am",
    "bs",
    "bz",
    "ch",
    "cool",
    "dhq",
    "dn",
    "fd",
    "gz",
    "han",
    "hx",
    "hxiao",
    "hxiu"
  }
  self._repl = {}
  for _, v in ipairs(tags) do
    self._repl[v] = string.format("<img src='ui://Emoji/%s'/>", v)
  end
end

function EmojiParser:parseText(text)
  return string.gsub(text, "%[:([%w]+)%]", function(s)
    return self._repl[s] or s
  end)
end

EmojiParser:init()
