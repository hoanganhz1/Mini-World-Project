local instance
local AIEditorFunction = Class("AIEditorFunction")

function AIEditorFunction:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorFunction.instance()
  end
  return instance
end

function AIEditorFunction:Init()
  self._callBacks = {}
  self._weakRecordTab = {}
  setmetatable(self._weakRecordTab, {__mode = "k"})
end

function AIEditorFunction:ClearUp()
  local miniFunction = ClassList.MiniUIFunction
  local MiniUIComponents = GetInst("MiniUIComponents")
  for i = 1, #self._callBacks do
    miniFunction.clearCallback(MiniUIComponents, self._callBacks[i])
  end
  self._callBacks = {}
end

function AIEditorFunction:HotFiles()
  local ugccommon = GetInst("UGCCommon")
  ugccommon:HotFixMvcClass("AIEditorFunction")
  ugccommon:HotFixMvcClass("AIEditorStageLayer")
  ugccommon:HotFixMvcClass("AIEditorDragNode")
  ugccommon:HotFixMvcClass("AIDataAdapter")
  ugccommon:HotFixMvcClass("AIEditorFactory")
  ugccommon:HotFixMvcClass("AIEditorScriptNode")
  ugccommon:HotFixMvcClass("AIEditorNode")
  ugccommon:HotFixMvcClass("AIEditorNodeContent")
  ugccommon:HotFixMvcClass("AIEditorCmdManager")
  ugccommon:HotFixMvcClass("AIEditorItemMenuTips")
  ugccommon:HotFixMvcClass("AIEditorMenuTips")
  ugccommon:HotFixMvcClass("AIEditorDeleteProjectTip")
  ugccommon:HotFixMvcClass("AIEditorProjectBindList")
  ugccommon:HotFixMvcClass("AIBlockWikiTip")
  ugccommon:HotFixMvcClass("AIEditorCommentsNode")
  ugccommon:HotFixMvcClass("AIEditorCommentsCreator")
  ugccommon:HotFixMvcClass("AIEditorCfgListCtrl")
  ugccommon:HotFixMvcClass("AIEditorCfgListModel")
  ugccommon:HotFixMvcClass("AIEditorCfgListView")
  ugccommon:HotFixMvcClass("AISearchMainCtrl")
  ugccommon:HotFixMvcClass("AISearchMainModel")
  ugccommon:HotFixMvcClass("AISearchMainView")
  ugccommon:HotFixMvcClass("AISearchResultCodeBlock")
  ugccommon:HotFixMvcClass("AISearchResultEnum")
  ugccommon:HotFixMvcClass("AIInspectorCtrl")
  ugccommon:HotFixMvcClass("AIInspectorModel")
  ugccommon:HotFixMvcClass("AIInspectorView")
  ugccommon:HotFixMvcClass("AIDataAdapter")
  ugccommon:HotFixMvcClass("AIEditorTreeListCtrl")
  ugccommon:HotFixMvcClass("AIEditorTreeListModel")
  ugccommon:HotFixMvcClass("AIEditorTreeListView")
  ugccommon:HotFixMvcClass("AIEditorLineRoot")
  ugccommon:HotFixMvcClass("AIEditorUIHelper")
  ugccommon:HotFixMvcClass("AIEditorFactory")
  ugccommon:HotFixMvcClass("AIEditorDecoratorNode")
  ugccommon:HotFixMvcClass("AIBlock")
  ugccommon:HotFixMvcClass("AIBlockContainer")
  ugccommon:HotFixMvcClass("AIBlockCustomVar")
  ugccommon:HotFixMvcClass("AIBlockDropDown")
  ugccommon:HotFixMvcClass("AIBlockField")
  ugccommon:HotFixMvcClass("AIBlockFieldFnParam")
  ugccommon:HotFixMvcClass("AIBlockInputColor")
  ugccommon:HotFixMvcClass("AIBlockInputVec3")
  ugccommon:HotFixMvcClass("AIBlockWikiTip")
  ugccommon:HotFixMvcClass("AICustomMessage")
  ugccommon:HotFixMvcClass("AICustomViewCtrl")
  ugccommon:HotFixMvcClass("AICustomViewView")
end

function AIEditorFunction:ScanDirFindSubDir(dir)
  local FileList = {}
  local srcdir = LuaInterface:getStdioRoot() .. dir
  local size = gFunc_directoryParseCreate(srcdir)
  for i = 1, size do
    local ok, name, bIsDir = gFunc_directoryParseGetResult(i - 1, "", true)
    if ok and name and bIsDir then
      local info = {}
      info.name = name
      info.bIsDir = bIsDir
      table.insert(FileList, info)
    end
  end
  return FileList
end

function AIEditorFunction:SetCallBack(...)
  local key = GetInst("MiniUIComponents"):setCallbackNew(...)
  if key then
    table.insert(self._callBacks, key)
  end
  return key
end

function AIEditorFunction:FuiUnRegCallBack(obj, key)
  if key then
    ClassList.MiniUIFunction.clearCallback(GetInst("MiniUIComponents"), key)
  end
end

function AIEditorFunction:GetLayer1TypeName(ty)
  local def = GetInst("AIDataAdapter").define.toolSortDef
  local cfg = def[ty] or def[1]
  return cfg.name
end

function AIEditorFunction:GetColorBlockType(ty)
  local def = GetInst("AIDataAdapter").define.toolSortDef
  local cfg = def[ty] or def[1]
  return cfg.color
end

function AIEditorFunction:GetLayer2Name(ty)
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
    [101] = GetS(3197),
    [102] = GetS(34185),
    [103] = GetS(90021),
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

function AIEditorFunction:GetVarlibName(sortix, group)
  local cfg = {
    [3] = {1018, 1019},
    [4] = {1031, 1033},
    [5] = {1025, 1067},
    [6] = {1028, 1068},
    [12] = {1040, 1070},
    [14] = {1045, 1071},
    [21] = {1001, 1063},
    [22] = {1002, 1062},
    [23] = {1005, 1064},
    [24] = {1010, 1065},
    [25] = {1014, 1066},
    [26] = {1032, 1069},
    [30] = {1048, 1201},
    [31] = {1106}
  }
  if cfg[sortix] then
    local id = cfg[sortix][group and 2 or 1]
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", id)
    if paramCsvDef then
      return paramCsvDef.Name
    end
  end
end

function AIEditorFunction:GetMouseIsRightButton(context)
  return self:GetMouseButton(context) == 1
end

function AIEditorFunction:GetMouseButton(context)
  if not GetClientInfo():isPC() then
    return 0
  end
  if not context then
    return 0
  end
  return context:getInput():getButton()
end

function AIEditorFunction:PlayPickUpSound(mergeType)
  if mergeType == AIDefine.merge.Be_param then
    GetMusicManager():PlaySound2D("sounds/misc/code_takeout.ogg", 1)
  end
end

function AIEditorFunction:PlaySound(dragInfo)
  if dragInfo.mergeType == nil then
    return
  end
  local mergeType = dragInfo.mergeType
  if mergeType == AIDefine.merge.Be_Decorator or mergeType == AIDefine.merge.Be_param then
    GetMusicManager():PlaySound2D("sounds/misc/code_place.ogg", 1)
  elseif mergeType == AIDefine.merge.Be_delete then
    GetMusicManager():PlaySound2D("sounds/misc/code_delete.ogg", 1)
  end
end

function AIEditorFunction:PosInRect(pos, rect)
  if not pos or not rect then
    return false
  end
  local xOk = pos.x >= rect[1].x and pos.x <= rect[2].x
  local yOk = pos.y >= rect[1].y and pos.y <= rect[2].y
  return xOk and yOk
end

function AIEditorFunction:CalRange(rectTab)
  local ret = {
    min = {
      x = math.pow(2, 31),
      y = math.pow(2, 31)
    },
    max = {
      x = -math.pow(2, 31),
      y = -math.pow(2, 31)
    }
  }
  for _, value in pairs(rectTab) do
    if value[1] and value[2] and value[1].x and value[1].y and value[2].x and value[2].y then
      ret.min.x = math.min(value[1].x, value[2].x, ret.min.x)
      ret.max.x = math.max(value[1].x, value[2].y, ret.max.x)
      ret.min.y = math.min(value[1].y, value[2].x, ret.min.y)
      ret.max.y = math.max(value[1].y, value[2].y, ret.max.y)
    end
  end
  return {
    ret.min,
    ret.max
  }
end

function AIEditorFunction:IsRunMode()
  if UGCModeMgr and UGCModeMgr:IsRunning() then
    return true
  elseif CurWorld and CurWorld:isGameMakerRunMode() then
    return true
  end
  return false
end
