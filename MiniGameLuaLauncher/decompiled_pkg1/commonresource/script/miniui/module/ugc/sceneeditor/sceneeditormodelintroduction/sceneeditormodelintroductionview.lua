local SceneEditorModelIntroductionView = Class("SceneEditorModelIntroductionView", ClassList.UIBaseView)

function SceneEditorModelIntroductionView:Create(param)
  return ClassList.SceneEditorModelIntroductionView.new(param)
end

function SceneEditorModelIntroductionView:Init(param)
end

function SceneEditorModelIntroductionView:InitUI()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function SceneEditorModelIntroductionView:RefreshUI(itemId)
  self.widgets = {}
  self.key = {}
  self.itemId = itemId
  if not self.msgHandler then
    self.msgHandler = GetInst("SceneEditorMsgHandler")
  end
  self.widgets.mask = self.root:getChild("mask")
  self:removeEventListener(self.widgets.mask, self.key.mask)
  self.key.mask = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mask, UIEventType_Click, function(obj, context)
    self:OnMaskDown()
  end)
  self.widgets.introduction = self.root:getChild("introduction")
  if self.widgets.introduction then
    self.widgets.close = self.widgets.introduction:getChild("close")
    self:removeEventListener(self.widgets.close, self.key.close)
    self.key.close = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.close, UIEventType_Click, function(obj, context)
      self:OnMaskDown()
    end)
    self.widgets.btnOk = self.widgets.introduction:getChild("btnOk")
    self:removeEventListener(self.widgets.btnOk, self.key.btnOk)
    self.key.btnOk = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnOk, UIEventType_Click, function(obj, context)
      self:OnMaskDown()
    end)
    self.widgets.icon = self.widgets.introduction:getChild("icon")
    if self.widgets.icon then
      MiniuiSetItemIcon(self.itemId, self.widgets.icon)
    end
    
    local function getitemdef(Id)
      if not Id or Id <= 0 then
        return nil
      end
      local def = ModEditorMgr:getBlockItemDefById(Id) or ModEditorMgr:getItemDefById(Id) or ItemDefCsv:get(Id)
      return def
    end
    
    local itemDef = getitemdef(self.itemId)
    if itemDef then
      self.widgets.name = self.widgets.introduction:getChild("name")
      if self.widgets.name and itemDef.Name then
        self.widgets.name:setText(itemDef.Name)
      end
      self.widgets.desc = self.widgets.introduction:getChild("desc")
      if self.widgets.desc and itemDef.Desc then
        self.widgets.desc:setText(GenerateUBBStr(itemDef.Desc))
      end
    end
    self.widgets.buttonRemind = self.widgets.introduction:getChild("buttonRemind")
    self:removeEventListener(self.widgets.buttonRemind, self.key.buttonRemind)
    self.key.buttonRemind = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRemind, UIEventType_Click, function(obj, context)
      self:OnButtonRemindDown(obj, context)
    end)
  end
end

function SceneEditorModelIntroductionView:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function SceneEditorModelIntroductionView:OnMaskDown()
  self.msgHandler:dispatcher(SceneEditorUIDef.common.close_model_introduction, {
    id = self.itemId
  })
end

function SceneEditorModelIntroductionView:OnButtonRemindDown(obj, context)
  local remind = obj:isSelected()
  local now = 0
  if remind then
    now = os.time()
  end
  setkv("oepn_model_introduction_time" .. tostring(self.itemId), now)
end
