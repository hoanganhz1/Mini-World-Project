local LogManager = Class("LogManager")
local filehandle

function LogManager:Init(param)
  if filehandle then
    filehandle:close()
  end
  local parth = "./data/log/"
  if not gFunc_isStdioDirExist(parth) then
    gFunc_makeStdioDir(parth)
  end
  filehandle = io.open(LuaInterface:getStdioRoot() .. "data/log/unittest.log", "w+")
end

function LogManager:MakeStr(tab)
  local m = ""
  for i, v in ipairs(tab) do
    if type(v) == "table" then
      local ss
      if v.toString then
        ss = v:toString()
      elseif table.tostring then
        ss = table.tostring(v)
      else
        ss = tostring(v)
      end
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      m = m .. ss .. " "
    end
  end
  m = m .. "\n"
  return m
end

function LogManager:Log(...)
  local a = {
    ...
  }
  local str = self:MakeStr(a)
  filehandle:write(str)
  filehandle:flush()
end

function LogManager:ExportReport(...)
  local a = {
    ...
  }
  local str = self:MakeStr(a)
  filehandle:write(str)
  filehandle:flush()
  self:MakeHtml(...)
end

local headHtml = "  <!DOCTYPE html>\n<html>\n<head>\n\t<meta charset=\"utf-8\">\n\t<title>\230\181\139\232\175\149\230\138\165\229\145\138</title>\n\t<link rel=\"stylesheet\" href=\"https://cdn.staticfile.org/twitter-bootstrap/3.3.7/css/bootstrap.min.css\">  \n\t<script src=\"https://cdn.staticfile.org/jquery/2.1.1/jquery.min.js\"></script>\n\t<script src=\"https://cdn.staticfile.org/twitter-bootstrap/3.3.7/js/bootstrap.min.js\"></script>\n</head>\n<body>\n\n\t<div class=\"container\">\n\t\t<div class=\"row clearfix\">\n\t\t\t<div class=\"col-md-12 column\">\n\t\t\t\t<div class=\"panel-group\" id=\"maingroup\">\n\n          <div class=\"panel panel-default\">\n          <div class=\"panel-heading\">\n            <table>\n              <tbody>\n                <tr>\n                  <td width=\"250\" ><font size=\"4\">\230\181\139\232\175\149\231\148\168\228\190\139\229\144\141\231\167\176</font></td>\n                  <td width=\"200\"><font color=\"#000000\" size=\"4\">\230\152\175\229\144\166\232\191\144\232\161\140\230\136\144\229\138\159</font></td>\n                  <td width=\"200\"><font color=\"#000000\" size=\"4\">\231\130\185\229\135\187\230\159\165\231\156\139\230\151\165\229\191\151</font></td>\n                </tr>\n              </tbody> \n              </table>\n            \n          </div>\n        \n        </div>\n"
local contentHtml = "  <div class=\"panel panel-default\">\n    <div class=\"panel-heading\">\n      <table>\n        <tbody>\n          <tr>\n            <td width=\"250\" ><font size=\"3\">$testName</font></td>\n            <td width=\"200\"><font color=\"$color\" size=\"3\">$isSuccess</font></td>\n            <td> <a class=\"panel-title\" data-toggle=\"collapse\" data-parent=\"#maingroup\" href=\"#$mainID\">\230\159\165\231\156\139\230\151\165\229\191\151</a></td>\n          </tr>\n        </tbody> \n        </table>\n      \n    </div>\n    <div id=\"$mainID\" class=\"panel-collapse collapse\">\n      <div class=\"panel-body\">\n        $log\n      </div>\n    </div>\n  </div>\n  \n"
local endHtml = "  </div>\n\t\t\t</div>\n\n\t\t\t<div class=\"col-md-12 column\">\n        <font size=\"3\">\230\128\187\229\133\177\230\181\139\232\175\149\231\148\168\228\190\139: $allSize \228\184\170\239\188\140\232\191\144\232\161\140\239\188\154$allTestNum \228\184\170\239\188\140   \230\136\144\229\138\159\239\188\154$successNum \228\184\170\239\188\140     \229\164\177\232\180\165: $failNum \228\184\170\227\128\130</font>\n\t\t\t</div>\n\t\t</div>\n\t</div>\n\n\n</body>\n</html>\n"

function LogManager:MakeHtml(logs)
  if not logs then
    return
  end
  local endStr = string.gsub(endHtml, "$allSize", tostring(logs.allSize))
  endStr = string.gsub(endStr, "$allTestNum", tostring(logs.runCaseNum))
  endStr = string.gsub(endStr, "$successNum", tostring(logs.successNum))
  endStr = string.gsub(endStr, "$failNum", tostring(logs.failNum))
  local content = ""
  for index, logTab in ipairs(logs.infos) do
    local itemStr = string.gsub(contentHtml, "$testName", tostring(logTab.caseName))
    itemStr = string.gsub(itemStr, "$isSuccess", tostring(logTab.isSuccess))
    local color = "#FF0000"
    if logTab.isSuccess then
      color = "#000000"
    end
    itemStr = string.gsub(itemStr, "$color", tostring(color))
    itemStr = string.gsub(itemStr, "$mainID", tostring("index_" .. tostring(index)))
    local logStr = ""
    logTab.logs = logTab.logs or {}
    for index, value in ipairs(logTab.logs) do
      logStr = logStr .. value .. "<br />"
    end
    itemStr = string.gsub(itemStr, "$log", tostring(logStr))
    content = content .. itemStr
  end
  local html = headHtml .. content .. endStr
  local file = io.open(LuaInterface:getStdioRoot() .. "data/log/unittest.html", "w+")
  file:write(html)
  file:flush()
  file:close()
end
