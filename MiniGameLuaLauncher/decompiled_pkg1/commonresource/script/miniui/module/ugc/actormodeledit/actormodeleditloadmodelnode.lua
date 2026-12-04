local ActorModelEditLoadModelNode = ClassEx("ActorModelEditLoadModelNode")

function ActorModelEditLoadModelNode:Create(param)
  return ClassList.ActorModelEditLoadModelNode.new(param)
end

function ActorModelEditLoadModelNode:Init(param)
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
end

function ActorModelEditLoadModelNode:Start()
  self:LinkUI()
  if self.widgets.typeList and self.widgets.typeList:getNumItems() >= 2 then
    self.widgets.typeList:getChildAt(0):setTitle(GetS(3698))
    self.widgets.typeList:getChildAt(1):setTitle(GetS(3627))
  end
  self:RegisterEvents()
end

function ActorModelEditLoadModelNode:OnShow()
  self:ShowUI()
  self.model.data.curSelEditableType = "map"
  self.model.data.curSelEditableModelIdx = 0
  self:UpdateLoadEditableActorModelFrame("map")
end

function ActorModelEditLoadModelNode:LinkUI()
  self.widgets = {}
  self.widgets.typeList = self.root:getChildByPath("typeList")
  self.widgets.modelList = self.root:getChildByPath("modelList")
  self.widgets.confirmBtn = self.root:getChildByPath("confirmBtn")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.modelStateController = self.root:getController("cModelState")
  self.modelStateController:setSelectedIndex(1)
end

function ActorModelEditLoadModelNode:Reset()
  self.root:setVisible(false)
end

function ActorModelEditLoadModelNode:onRemove()
  self:UnRegisterEvents()
end

function ActorModelEditLoadModelNode:GetEvents()
  local events = {}
  return events
end

function ActorModelEditLoadModelNode:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyConfirmBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.OnConfirmBtnClicked then
      self:OnConfirmBtnClicked()
    end
  end)
  self.evKeyTypeListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
    if self.OnTypeListItemClicked then
      self:OnTypeListItemClicked()
    end
  end)
  self.evKeyModelListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelList, UIEventType_ClickItem, function(obj, context)
    if self.OnModelListItemClicked then
      self:OnModelListItemClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.modelList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnModelListItemRenderer then
      self:OnModelListItemRenderer(comp, idx, obj)
    end
  end)
end

function ActorModelEditLoadModelNode:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyConfirmBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.confirmBtn, self.evKeyConfirmBtnClicked)
    self.evKeyConfirmBtnClicked = nil
  end
  if self.evKeyTypeListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeList, self.evKeyTypeListItemClicked)
    self.evKeyTypeListItemClicked = nil
  end
  if self.evKeyModelListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelList, self.evKeyModelListItemClicked)
    self.evKeyModelListItemClicked = nil
  end
end

function ActorModelEditLoadModelNode:ShowUI()
  self.root:setVisible(true)
end

function ActorModelEditLoadModelNode:OnCloseBtnClicked()
  self:Reset()
end

function ActorModelEditLoadModelNode:OnConfirmBtnClicked()
  if self.model.data.t_EditableActorModel[self.model.data.curSelEditableType][self.model.data.curSelEditableModelIdx] then
    local modelMark = self.model.data.t_EditableActorModel[self.model.data.curSelEditableType][self.model.data.curSelEditableModelIdx].modelmark
    CustomModelMgr:loadEditableCustomActorModel(modelMark)
    self:OnCloseBtnClicked()
    if self.parent then
      self.parent:OnLoadModelReturn()
    end
  end
end

function ActorModelEditLoadModelNode:OnTypeListItemClicked()
  local selectedIdx = self.widgets.typeList:getSelectedIndex()
  self:SetTypeListSelectedIndex(selectedIdx)
end

function ActorModelEditLoadModelNode:OnModelListItemClicked()
  local selectedIdx = self.widgets.modelList:getSelectedIndex()
  self.model.data.curSelEditableModelIdx = selectedIdx + 1
end

function ActorModelEditLoadModelNode:OnModelListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  local dataList = self.model.data.t_EditableActorModel.map
  local icon = item:getChild("icon")
  local name = item:getChild("name")
  if not (dataList and icon) or not name then
    return
  end
  if idx + 1 <= #dataList then
    MiniuiSetModelIcon(icon, dataList[idx + 1].modelmark, ACTOR_MODEL)
    name:setText(dataList[idx + 1].modelname or "???")
  end
end

function ActorModelEditLoadModelNode:UpdateLoadEditableActorModelFrame(type)
  local t
  if type == "map" then
    self.widgets.typeList:setSelectedIndex(0)
    self:SetTypeListSelectedIndex(MAP_MODEL_CLASS)
  elseif type == "res" then
    self.widgets.typeList:setSelectedIndex(1)
    self:SetTypeListSelectedIndex(RES_MODEL_CLASS)
  end
end

function ActorModelEditLoadModelNode:SetTypeListSelectedIndex(index)
  local t
  if index == MAP_MODEL_CLASS then
    t = self.model.data.t_EditableActorModel.map
  elseif index == RES_MODEL_CLASS then
    if IsRoomClient() then
      self.widgets.typeList:setSelectedIndex(0)
      ShowGameTips(GetS(3945, 3))
      return
    end
    t = self.model.data.t_EditableActorModel.res
  end
  if t then
    local num = #t
    self.widgets.modelList:setNumItems(num)
    if 0 < num then
      self.modelStateController:setSelectedIndex(1)
    else
      self.modelStateController:setSelectedIndex(0)
    end
  end
end
