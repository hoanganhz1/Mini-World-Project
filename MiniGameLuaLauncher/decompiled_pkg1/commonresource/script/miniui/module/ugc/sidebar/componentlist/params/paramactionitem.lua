local ParamActionItem = ClassEx("ParamActionItem", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamActionItem:Init(params)
  self.value = self:GetValue()
  self.config = params.cfg
  self.arrayIdx = self.config.arrayIdx
  self:CreateUI()
end

function ParamActionItem:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "action_item")
  self.switch = self.uiNode:getChild("switch")
  self.icon = self.uiNode:getChild("icon")
  self.remove = self.uiNode:getChild("remove")
  self.edit = self.uiNode:getChild("select")
  self.controller = self.uiNode:getController("status")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self, true)
  self.edit:addEventListener(UIEventType_Click, function(context)
    self:OnEditor()
  end)
  self.remove:addEventListener(UIEventType_Click, function(context)
    local param = {
      rihtCallback = function(data)
        if self.config.parent then
          self.config.parent:RemoveItem(self)
        end
      end,
      rihtIconUrl = "ui://ugc_common/image/btnDel",
      leftCallback = function(data)
      end,
      showText = "\231\161\174\229\174\154\229\136\160\233\153\164\232\183\175\229\190\132\231\130\185\229\144\151\239\188\159"
    }
    GetInst("ComDiaLogMgr"):ShowDialog(param)
  end)
  self.switch:addEventListener(UIEventType_Click, function(context)
    local enable = self:GetValue("isEnable")
    self:CreateModifyPropertyCmd(not enable, enable, "isEnable")
  end)
  self:RefreshUI()
  if self.config.isRemove then
    self:OnUpdateStatus(self.config.isRemove)
  end
end

function ParamActionItem:OnValueChanged(value)
  self:RefreshSwitch(value)
end

function ParamActionItem:SetData(value)
end

function ParamActionItem:RefreshSwitch(switch)
  if self.switch then
    self.switch:setSelected(switch)
  end
end

function ParamActionItem:RefreshActionType(typ)
  local urls = {
    [Mini.Action.ActionType.Line] = "ui://ugc_resourcesidebar/lineIcon",
    [Mini.Action.ActionType.Circle] = "ui://ugc_resourcesidebar/roundIcon",
    [Mini.Action.ActionType.Pendulum] = "ui://ugc_resourcesidebar/radianIcon",
    [Mini.Action.ActionType.Path] = "ui://ugc_resourcesidebar/PathIcon",
    [Mini.Action.ActionType.Scale] = "ui://ugc_resourcesidebar/ScaleIcon",
    [Mini.Action.ActionType.ScaleAll] = "ui://ugc_resourcesidebar/ScaleAllIcon"
  }
  if self.icon and typ and urls[typ] then
    self.icon:setURL(urls[typ])
  end
end

function ParamActionItem:RefreshName(name)
  local title = self.uiNode:getChild("title")
  if title then
    title:setText(name)
  end
end

function ParamActionItem:RefreshUI()
  local enable = self:GetValue("isEnable")
  local actionType = self:GetValue("actionType")
  local displayName = self:GetValue("displayName")
  self:RefreshName(displayName)
  self:RefreshActionType(actionType)
  self:RefreshSwitch(enable)
end

function ParamActionItem:RegisterUIEvent()
  self.iconClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.iconBtn, UIEventType_Click, function(obj, context)
    self:ShowSelector()
  end)
end

function ParamActionItem:UnRegisterUIEvent()
  if self.iconClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.iconBtn, self.iconClick)
    self.iconClick = nil
  end
end

function ParamActionItem:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamActionItem:RefreshValue(value)
end

function ParamActionItem:GetEvents()
  local events = {
    [SceneEditorUIDef.common.Notify_Refresh_PropertyUI] = function(eventName, param)
      if param.componentId == "ActionGroup" and param.propertyId == "actionArray" and param.key == "isEnable" and param.arrayIdx == self.arrayIdx then
        self:OnValueChanged(param.value)
      end
    end
  }
  return events
end

function ParamActionItem:OnEditor()
  local displayName = ""
  if self.config.item and self.config.item.value then
    displayName = self.config.item.value.displayName
  end
  GetInst("ParamUIHelper"):SetLayer2Data(self.componentId, self.id, self.arrayIdx)
  GetInst("ParamUIHelper"):GotoActionPropertysPage(self.arrayIdx, self.componentId, self.id, displayName, function()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
    if tolua.isnull(self.uiNode) then
      return
    end
    self:RefreshUI()
  end)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  local actionType = self:GetValue("actionType")
  if actionType == Mini.Action.ActionType.Line then
    local speedX = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "speedX")
    local speedY = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "speedY")
    local speedZ = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "speedZ")
    local runTime = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "runTime")
    local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "relativeType")
    local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
    if type(runTime) ~= "number" then
      return
    end
    local offset = Rainbow.Vector3f(0, 0, 0)
    if type(speedX) == "number" then
      offset.x = speedX * runTime
    end
    if type(speedY) == "number" then
      offset.y = speedY * runTime
    end
    if type(speedZ) == "number" then
      offset.z = speedZ * runTime
    end
    local extraData = string.format("%d,%d", Mini.Action.ActionType.Line, self.arrayIdx)
    GetInst("SceneTreeInterface"):CreateTransparentActor(self.objId, offset, extraData, "", isUseWorldPos)
  elseif actionType == Mini.Action.ActionType.Circle or actionType == Mini.Action.ActionType.Pendulum then
    local centerValue = GetInst("SceneTreeInterface"):GetSceneNodeValue("ActionGroup", "center")
    local angleX = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "angleX")
    local angleY = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "angleY")
    local angleZ = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "angleZ")
    local runTime = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "runTime")
    local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "relativeType")
    local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
    if type(centerValue) ~= "table" or type(angleX) ~= "number" or type(angleY) ~= "number" or type(angleZ) ~= "number" or type(runTime) ~= "number" then
      return
    end
    local indicatorType = 1
    if math.abs(angleX) < 0.01 and math.abs(angleY) < 0.01 and math.abs(angleZ) < 0.01 then
      GetInst("SceneTreeInterface"):HideActionIndicator(indicatorType)
      return
    end
    local rotation = Rainbow.Vector3f(angleX, angleY, angleZ)
    local offset = Rainbow.Vector3f(centerValue.x, centerValue.y, centerValue.z)
    if actionType == Mini.Action.ActionType.Pendulum then
    elseif actionType == Mini.Action.ActionType.Circle then
    end
    GetInst("SceneTreeInterface"):ShowActionIndicator(self.objId, indicatorType, offset, rotation, runTime, isUseWorldPos)
  elseif actionType == Mini.Action.ActionType.Path then
    local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "relativeType")
    local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
    local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "paths")
    local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
    for index, path in ipairs(paths or {}) do
      local pathValue = path:GetValue()
      if pathValue and type(pathValue.pos) == "table" then
        local time = pathValue.time
        local pos = pathValue.pos
        local displayName = pathValue.displayName
        local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
        if type(pos.x) == "number" then
          offset.x = offset.x + pos.x
        end
        if type(pos.y) == "number" then
          offset.y = offset.y + pos.y
        end
        if type(pos.z) == "number" then
          offset.z = offset.z + pos.z
        end
        local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, self.arrayIdx, index)
        GetInst("SceneTreeInterface"):CreateTransparentActor(self.objId, offset, extraData, displayName, isUseWorldPos)
        lastPathsOffset = offset
      end
    end
  end
end

function ParamActionItem:OnUpdateStatus(isRemove)
  if self.controller then
    if not isRemove then
      self.controller:setSelectedIndex(0)
    else
      self.controller:setSelectedIndex(1)
    end
  end
end

function ParamActionItem:SetArrayIdx(idx)
  self.arrayIdx = idx
end
