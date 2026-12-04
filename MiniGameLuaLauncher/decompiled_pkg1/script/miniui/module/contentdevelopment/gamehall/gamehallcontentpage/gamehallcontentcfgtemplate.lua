local GameHallContentCfgTemplate = ClassEx("GameHallContentCfgTemplate")

function GameHallContentCfgTemplate:Init(param)
end

function GameHallContentCfgTemplate:InitCfg(param, uiname, subPages)
  local toolInterface = GetInst("GameHallToolInterface")
  self.title = toolInterface:TransTextToStringdef(param.title)
  self.name = uiname
  self.localurls = self:_CheckUrls(param.localurls)
  self.httpurls = self:_CheckUrls(param.httpurls)
  self.hideCreate = param.hideCreate
  self.hideTeam = param.hideTeam
  self.hideScan = param.hideScan
  self.subPages = subPages
  self.RptCompID = param.RptCompID
  self.RptCardID = param.RptCardID
  self.cfg_token = param.cfg_token
end

function GameHallContentCfgTemplate:_CheckUrls(urls)
  local ret = {}
  if "table" == type(urls) then
    ret[1] = self:_CheckString(urls[1])
    ret[2] = self:_CheckString(urls[2])
  end
  return ret
end

function GameHallContentCfgTemplate:_CheckString(str)
  local ret
  if "string" == type(str) and "" ~= str then
    ret = str
  end
  return ret
end

function GameHallContentCfgTemplate:CheckAvailable()
  local ret = false
  if not self.name then
  elseif not self.param then
  elseif #self.param.contents == 0 then
  else
    repeat
      ret = true
      break -- pseudo-goto
    until true
  end
  return ret
end

function GameHallContentCfgTemplate:GetCfgToken()
  return self.cfg_token
end
