local RESULT_LIMIT = "30"
local BELOW_INSTALLED_APPS = -10000

local function toResults(stdout)
  local results = {}
  for line in string.gmatch(stdout, "[^\n]+") do
    local binary, attr, hasDesktopEntry = string.match(line, "^([^\t]+)\t([^\t]+)\t([01])$")
    if binary then
      local isApp = hasDesktopEntry == "1"
      local package = "nixpkgs#" .. string.gsub(attr, "%.out$", "")
      table.insert(results, {
        id = `{isApp and "app" or "shell"}\t{attr}\t{binary}`,
        title = binary,
        subtitle = isApp and package or `{package} · terminal`,
        glyph = isApp and "package" or "terminal",
        score = BELOW_INSTALLED_APPS - #results,
      })
    end
  end
  return results
end

function onQuery(text)
  local query = string.match(text, "^%s*(.-)%s*$")
  if query == "" then
    launcher.setResults(text, {})
    return
  end

  noctalia.runAsync({ "noctalia-comma", "search", query, RESULT_LIMIT }, function(result)
    if not result or result.exitCode ~= 0 then
      launcher.setResults(text, {})
      return
    end
    launcher.setResults(text, toResults(result.stdout))
  end)
end

function onActivate(id)
  local mode, attr, binary = string.match(id, "^(%a+)\t([^\t]+)\t(.+)$")
  if mode == "app" then
    noctalia.runAsync({ "noctalia-comma", "app", attr, binary })
  elseif mode == "shell" then
    noctalia.runAsync({ "xdg-terminal-exec", "noctalia-comma", "shell", attr, binary })
  end
end
