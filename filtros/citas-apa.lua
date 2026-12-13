-- Citas APA: localizadores tal como están escritos (HTML) y citas narrativas «Autor (año)» (Typst)
local function split_loc(c)
  local s = pandoc.utils.stringify(c.suffix)
  if s:match("^,%s*%S") then
    local t = s:gsub("^,%s*", "")
    return t
  end
  return nil
end

if FORMAT:match("html") then
  function Cite(el)
    for _, c in ipairs(el.citations) do
      local loc = split_loc(c)
      if loc then c.suffix = pandoc.Inlines{pandoc.RawInline("html", loc)} end
    end
    return el
  end
elseif FORMAT:match("typst") then
  function Cite(el)
    local narr = true
    for _, c in ipairs(el.citations) do
      if c.mode ~= "SuppressAuthor" then narr = false end
    end
    if not narr then return nil end
    local parts = {}
    for _, c in ipairs(el.citations) do
      local loc = split_loc(c)
      local p = "#cite(<" .. c.id .. ">, form: \"year\")"
      if loc then p = p .. ", " .. loc:gsub("([%[%]#*_<>@$\\])", "\\%1") end
      table.insert(parts, p)
    end
    return pandoc.RawInline("typst", "(" .. table.concat(parts, "; ") .. ")")
  end
end
