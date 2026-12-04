local UGCSelectorInterface = Class("UGCSelectorInterface")
local instance

function UGCSelectorInterface:GetInst()
  if instance == nil then
    instance = ClassList.UGCSelectorInterface.instance()
  end
  return instance
end

function UGCSelectorInterface:Init()
  self.inited = false
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
end

function UGCSelectorInterface:QuitWorld()
  self._rootScaleWidth = 1
  self._rootScaleHeight = 1
end

function UGCSelectorInterface:InitSelector(params)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/ugc_propertiesSelector"
  })
  self.selectorMain = UIPackage:createObject("ugc_propertiesSelector", "selectorMainFrame")
  self.selectorMain:setName("selectorMain")
  if params.parentView then
    params.parentView:addChild(self.selectorMain)
  else
    ShowGameTips("ShowSelecotor no parentView!!!!")
    return
  end
  local selectorParams = params
  selectorParams.root = self.selectorMain
  self.selectorCtrl = ClassList.UGCSelectorMainCtrl.new(selectorParams)
  self.selectorView = ClassList.UGCSelectorMainView.new(selectorParams)
  self.selectorModel = ClassList.UGCSelectorMainModel.new(selectorParams)
  self.selectorCtrl.model = self.selectorModel
  self.selectorCtrl.view = self.selectorView
  self.inited = true
end

function UGCSelectorInterface:ShowSelecotor(params)
  if not params or not params.paramid and not params.selectCfg then
    ShowGameTips("ShowSelecotor no params.paramid and no params.selectCfg!!!!")
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/ugc_propertiesSelector"
  })
  GetInst("MiniUIManager"):OpenUI("selectorMainFrame", "miniui/miniworld/ugc_propertiesSelector", "UGCSelectorMainAutoGen", params)
end

function UGCSelectorInterface:HideSelecotor()
  if GetInst("MiniUIManager"):IsShown("UGCSelectorMainAutoGen") then
    GetInst("MiniUIManager"):HideUI("UGCSelectorMainAutoGen")
  end
end

function UGCSelectorInterface:CloseSelecotor()
  GetInst("MiniUIManager"):CloseUI("UGCSelectorMainAutoGen")
end

function UGCSelectorInterface:RemoveSelecotor()
end

function UGCSelectorInterface:IsSceneFilterLocal()
  return false
end

function UGCSelectorInterface:IsUseSelector(dataList, leftOrRight)
  if not dataList or #dataList < 3 then
    return
  end
  local ret = true
  local lrFlag = tonumber(dataList[2])
  local sfFlag = tonumber(dataList[3])
  if leftOrRight == 0 and lrFlag == 0 then
    ret = false
  end
  if self:IsSceneFilterLocal() and sfFlag == 0 then
    ret = false
  end
  return ret
end

function UGCSelectorInterface:GetFirstLevelGroup(param)
  local data = {}
  local curSelectId = 0
  local paramId = param.paramid
  local valueType = param.valuetype
  local value = param.value
  local leftOrRight = param.leftorright
  local scriptTitle = param.scripttitle
  local hidePreview = param.hidePreview
  local blockCfgID = param.blockCfgID
  local specialIDList = param.specialIDList
  if paramId then
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramId)
    if not paramCsvDef then
      return nil
    end
    local csvdef = paramCsvDef
    for key, value in pairs(UGCSelectorDef.selectorSourceType) do
      if csvdef[value] then
        local sps = utils.split(csvdef[value], "|")
        local curid = tonumber(sps[1])
        if curid ~= 0 and self:IsUseSelector(sps, leftOrRight) then
          local curData = {
            itype = curid,
            valueType = UGCSelectorCfg.selectcfg[value].valueType,
            paramId = paramId,
            defname = UGCSelectorCfg.selectcfg[value].GetTypeName and UGCSelectorCfg.selectcfg[value].GetTypeName(curid) or 0,
            iconpath = UGCSelectorCfg.selectcfg[value].geticon and UGCSelectorCfg.selectcfg[value].geticon(curid) or {"", ""},
            opkey = UGCSelectorCfg.selectcfg[value].getCtrl and UGCSelectorCfg.selectcfg[value].getCtrl(curid) or 0,
            defaultValue = UGCSelectorCfg.selectcfg[value].valueType == valueType and value or nil,
            paramName = csvdef.Name,
            leftOrRight = leftOrRight,
            scriptTitle = scriptTitle,
            checktype = UGCSelectorCfg.selectcfg[value].CheckType and UGCSelectorCfg.selectcfg[value].CheckType(csvdef.CheckType) or nil,
            parentblock = UGCSelectorCfg.selectcfg[value].GetParentBlockID and UGCSelectorCfg.selectcfg[value].GetParentBlockID(param, curid) or nil,
            anyValFilterList = specialIDList,
            blockCfgID = blockCfgID,
            hidePreview = hidePreview
          }
          if not UGCSelectorCfg.selectcfg[value].CheckProject or not UGCSelectorCfg.selectcfg[value].CheckProject(paramId, param.projectID) then
            if param.projectID then
              curData.projectID = param.projectID
            end
            table.insert(data, curData)
          end
          if valueType and valueType == UGCSelectorCfg.selectcfg[value].valueType then
            curSelectId = #data
          end
        end
      end
    end
  else
    local config = param.selectCfg
    if not config then
      ShowGameTips("ShowSelecotor no selectCfg and paramid !!!!")
      return
    end
    for index, cfg in ipairs(config) do
      local curid = cfg.resource
      local key = cfg.sourceType
      local scenceType = cfg.scenceType
      local curData = {
        itype = curid,
        valueType = UGCSelectorCfg.selectcfg[key].valueType,
        defname = UGCSelectorCfg.selectcfg[key].GetTypeName and UGCSelectorCfg.selectcfg[key].GetTypeName(curid) or 0,
        iconpath = UGCSelectorCfg.selectcfg[key].geticon and UGCSelectorCfg.selectcfg[key].geticon(curid) or {"", ""},
        opkey = UGCSelectorCfg.selectcfg[key].getCtrl and UGCSelectorCfg.selectcfg[key].getCtrl(curid) or 0,
        defaultValue = UGCSelectorCfg.selectcfg[key].valueType == valueType and value or nil,
        leftOrRight = leftOrRight,
        scriptTitle = scriptTitle,
        checktype = UGCSelectorCfg.selectcfg[key].CheckType and UGCSelectorCfg.selectcfg[key].CheckType(csvdef.CheckType) or nil,
        parentblock = UGCSelectorCfg.selectcfg[key].GetParentBlockID and UGCSelectorCfg.selectcfg[key].GetParentBlockID(param, curid) or nil,
        anyValFilterList = specialIDList,
        blockCfgID = blockCfgID,
        hidePreview = hidePreview,
        scenceType = scenceType
      }
      table.insert(data, curData)
      if valueType and valueType == UGCSelectorCfg.selectcfg[key].valueType then
        curSelectId = #data
      end
    end
  end
  return curSelectId, data
end

function UGCSelectorInterface:GetMouseIsRightButton(context)
  return self:GetMouseButton(context) == 1
end

function UGCSelectorInterface:GetMouseButton(context)
  if not GetClientInfo():isPC() then
    return 0
  end
  if not context then
    return 0
  end
  return context:getInput():getButton()
end

function UGCSelectorInterface:GetBaseSize()
  local screenSize = GRoot:getInstance():getSize()
  return {
    width = screenSize.width / self._rootScaleWidth,
    height = screenSize.height / self._rootScaleHeight
  }
end

function UGCSelectorInterface:SetRootScale(width, height)
  self._rootScaleWidth = width
  self._rootScaleHeight = height
end

function UGCSelectorInterface:GetRootScale()
  return self._rootScaleWidth, self._rootScaleHeight
end

function UGCSelectorInterface:GetLayer1TypeName(ty)
  local def = GetInst("VisualCodeDataManager").define.toolSortDef
  local cfg = def[ty] or def[1]
  return cfg.name
end

function UGCSelectorInterface:GetColorShowblockType(ty)
  local def = GetInst("VisualCodeDataManager").define.toolSortDef
  local cfg = def[ty] or def[1]
  return cfg.color
end

function UGCSelectorInterface:GetLayer2Name(ty)
  local cfg = {
    [1] = GetS(8507),
    [2] = GetS(300152),
    [3] = GetS(3817),
    [4] = GetS(3932),
    [5] = GetS(3931),
    [6] = GetS(3933),
    [7] = GetS(15452),
    [8] = GetS(588),
    [9] = GetS(4544),
    [10] = GetS(300153),
    [11] = GetS(300154),
    [12] = GetS(300155),
    [13] = GetS(300156),
    [14] = GetS(25410),
    [15] = GetS(16107),
    [16] = GetS(300157),
    [17] = GetS(20135),
    [18] = GetS(300260),
    [19] = GetS(300261),
    [21] = 1001,
    [22] = 1002,
    [23] = 1005,
    [24] = 1010,
    [25] = 1014,
    [26] = 1032,
    [27] = 1084,
    [28] = 1085,
    [29] = 1037,
    [10001] = GetS(300167),
    [10002] = GetS(300178)
  }
  ty = tonumber(ty)
  if type(cfg[ty]) == "number" then
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", cfg[ty])
    if paramCsvDef then
      return paramCsvDef.Name
    end
    return cfg[1]
  end
  return cfg[ty] or cfg[1]
end
