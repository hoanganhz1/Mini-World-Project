local GameHallContentCfgHome = ClassEx("GameHallContentCfgHome", ClassList.GameHallContentCfgTemplate)

function GameHallContentCfgHome:Init(param)
  self:InitCustom(param)
end

function GameHallContentCfgHome:InitCustom(param)
  local cfgParam = param.cfgParam
  local subPages = {}
  for index, value in ipairs(cfgParam.subPages) do
    local param = copy_table(value)
    param.cfg_frame = cfgParam.cfg_frame
    param.parent_RptCardID = cfgParam.RptCardID
    local subPageCfg = ClassList[value.cfgClassName].new(param)
    table.insert(subPages, subPageCfg)
  end
  self:InitCfg(cfgParam, "GameHallContentPage", subPages)
end
