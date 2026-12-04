local NodePool = ClassEx("NodePool")
local paramType = _G.ParamTypeDef.paramType
local instance

function NodePool:GetInst()
  if not instance then
    instance = ClassList.NodePool.instance()
  end
  return instance
end

function NodePool:Init()
  self._paramsList = {}
  self._paramsFuiPool = {}
  self._poolHasInit = false
  self:BindParamType()
end

function NodePool:Release()
  for paramType, list in pairs(self._paramsFuiPool) do
    for i, fuiNode in ipairs(list) do
      fuiNode:release()
    end
  end
  self._poolHasInit = false
end

function NodePool:BindParamType()
  self._paramsList = {}
  self._paramsList[ComponentUIStyle.Jump] = {
    url = "ui://ugc_resourcesidebar/jump_to_layer2_param",
    ClassType = ClassList.ParamJumpTolayer2,
    initNumber = 1
  }
  self._paramsList[SceneTreeDefine.DataType.Number.type] = {
    url = "ui://ugc_resourcesidebar/value_param",
    ClassType = ClassList.ParamValue,
    initNumber = 5
  }
  self._paramsList[SceneTreeDefine.DataType.Boolean.type] = {
    url = "ui://ugc_resourcesidebar/switch_param",
    ClassType = ClassList.ParamSwitch,
    initNumber = 0
  }
  self._paramsList[SceneTreeDefine.DataType.Vector3.type] = {
    url = "ui://ugc_resourcesidebar/position_param",
    ClassType = ClassList.ParamPosition,
    initNumber = 0
  }
  self._paramsList[SceneTreeDefine.DataType.String.type] = {
    url = "ui://ugc_resourcesidebar/text_param",
    ClassType = ClassList.ParamText,
    initNumber = 5
  }
  self._paramsList[SceneTreeDefine.DataType.Color.type] = {
    url = "ui://ugc_resourcesidebar/color_param",
    ClassType = ClassList.ParamColor,
    initNumber = 5
  }
  self._paramsList[SceneTreeDefine.DataType.Area.type] = {
    url = "ui://ugc_resourcesidebar/area_param",
    ClassType = ClassList.ParamArea,
    initNumber = 5
  }
  self._paramsList[SceneTreeDefine.DataType.Broadcast.type] = {
    url = "ui://ugc_resourcesidebar/broadcast_param",
    ClassType = ClassList.ParamBroadcast,
    initNumber = 2
  }
  self._paramsList[SceneTreeDefine.DataType.Model.type] = {
    url = "ui://ugc_resourcesidebar/model_param",
    ClassType = ClassList.ParamModel,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.EnumDrapdown] = {
    url = "ui://ugc_resourcesidebar/EnumDrapdown_param",
    ClassType = ClassList.ParamEnumDrapdown,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.EnumList] = {
    url = "ui://ugc_resourcesidebar/enumMultitlp_param",
    ClassType = ClassList.ParamEnumList,
    initNumber = 0
  }
  self._paramsList[SceneTreeDefine.DataType.CheckList.type] = {
    url = "ui://ugc_resourcesidebar/checkList_param",
    ClassType = ClassList.ParamCheckList,
    initNumber = 0
  }
  self._paramsList[SceneTreeDefine.DataType.Material.type] = {
    url = "ui://ugc_resourcesidebar/model_param",
    ClassType = ClassList.ParamMaterial,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.EnumController] = {
    url = "ui://ugc_resourcesidebar/EnumDrapdown_param",
    ClassType = ClassList.ParamEnumController,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.ActionArray] = {
    url = "ui://ugc_resourcesidebar/action_param",
    ClassType = ClassList.ParamActionArray,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.ActionItem] = {
    url = "ui://ugc_resourcesidebar/action_item",
    ClassType = ClassList.ParamActionItem,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.ModelAttrArray] = {
    url = "ui://ugc_resourcesidebar/action_param",
    ClassType = ClassList.ParamModelAttrArray,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.PreViewButton] = {
    url = "ui://ugc_resourcesidebar/button_param",
    ClassType = ClassList.ParamButton,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.Effect] = {
    url = "ui://ugc_resourcesidebar/effect_param",
    ClassType = ClassList.ParamEffect,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.Vector3AnchorPoint] = {
    url = "ui://ugc_resourcesidebar/Vector3AnchorPoint",
    ClassType = ClassList.ParamAnchorPoint,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.Paths] = {
    url = "ui://ugc_resourcesidebar/path_param",
    ClassType = ClassList.ParamPathArray,
    initNumber = 0
  }
  self._paramsList[ComponentUIStyle.PathPoint] = {
    url = "ui://ugc_resourcesidebar/path_item",
    ClassType = ClassList.ParamPathItem,
    initNumber = 0
  }
end

function NodePool:PoolInit()
  self._paramsFuiPool = {}
  for paramTy, item in pairs(self._paramsList) do
    local number = item.initNumber
    self._paramsFuiPool[paramTy] = {}
    if 0 < number then
      local objectName = string.gsub(item.url, "ui://ugc_resourcesidebar/", "")
      local fuiNode = UIPackage:createObject("ugc_resourcesidebar", objectName)
      fuiNode:retain()
      table.insert(self._paramsFuiPool[paramTy], fuiNode)
    end
  end
  self._poolHasInit = true
end

function NodePool:GetClassType(paramType, paramStyle)
  local paramsDef = paramStyle and self._paramsList[paramStyle] or paramType and self._paramsList[paramType]
  if not paramsDef then
    MiniLog("!Error type and style not Define UI")
  end
  return paramsDef.ClassType
end
