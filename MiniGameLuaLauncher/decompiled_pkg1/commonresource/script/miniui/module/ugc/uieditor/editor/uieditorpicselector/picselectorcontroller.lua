local PicSelectorController = ClassEx("PicSelectorController", ClassList.UIEditorBaseNode)

function PicSelectorController:onLoad()
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip)
  self.rootNode:makeFullScreen()
  self.components = {}
  self.widget = {}
end

function PicSelectorController:InitComponents()
  self.widget.selector = self.rootNode:getChild("m_selector")
  self.components.selectorNode = ClassList.PicSelectorNode.new({
    parent = self,
    rootNode = self.widget.selector,
    model = self.model,
    callback = self.callback
  })
  self.widget.quickAdd = self.rootNode:getChild("m_quickAdd")
  self.components.quickAddNode = ClassList.QuickAddNode.new({
    parent = self,
    rootNode = self.widget.quickAdd,
    model = self.model,
    callback = self.callback
  })
end

function PicSelectorController:init(param)
  param = param or {}
  self.param = param
  self.model = param.model
  
  function self.callback(...)
    if not self.hasCallBack then
      param.callbackSelectItem(...)
      self.hasCallBack = true
    end
  end
  
  self.OPEN_TYPE = {
    ADD = 1,
    TRIGGER = 2,
    CHANGED = 3,
    UGCENVSETTING = 4
  }
  self.openType = param.openType or self.OPEN_TYPE.ADD
  self:InitComponents()
  self:InitUI()
end

function PicSelectorController:InitUI()
  self.widget.mask = self.rootNode:getChild("button_mask")
  if self.widget.mask then
    self:AddEventListener(self.widget.mask, UIEventType_Click, function(context)
      self:CloseUI()
    end)
    local tex = self.widget.mask:getChild("texture")
    if tex then
      tex:setVisible(true)
    end
  end
  if self.components.quickAddNode then
    local b_show = self.OPEN_TYPE.ADD == self.openType
    self.components.quickAddNode:setVisible(b_show)
    if b_show then
      self.components.quickAddNode:InitUI(self.openType)
    end
  end
  if self.components.selectorNode then
    local b_show = self.OPEN_TYPE.ADD ~= self.openType
    self.components.selectorNode:setVisible(b_show)
    if b_show then
      self.components.selectorNode:InitUI(self.openType)
    end
  end
  self:ChangeTitleTxt()
  self:registerMsg()
end

function PicSelectorController:ChangeTitleTxt()
  local titleTxt = self.rootNode:getChildByPath("m_selector.title")
  if titleTxt and self.param.title then
    titleTxt:setText(self.param.title)
  end
end

function PicSelectorController:ToggleToSelectUI(type)
  if self.components.selectorNode then
    self.components.selectorNode:setVisible(true)
    self.components.selectorNode:InitUI(self.openType, type)
  end
  if self.components.quickAddNode then
    self.components.quickAddNode:setVisible(false)
  end
end

function PicSelectorController:onShow()
end

function PicSelectorController:onRemove()
  GetInst("UIEditorPicSelectorMgr"):leaveUI()
end

function PicSelectorController:onHide()
  GetInst("UIEditorPicSelectorMgr"):leaveUI()
end

function PicSelectorController:CloseUI()
  if self.callback then
    self.callback()
  end
  GetInst("MiniUIManager"):CloseUI("PicSelectorController")
end

function PicSelectorController:ShowAddNew(type, isAddChild)
  if type == UICOMPONENT_TEXTURE then
    self:ToggleToSelectUI(type)
  elseif type == UICOMPONENT_LABEL then
    if self.callback then
      self.callback(type, GetS(4767), isAddChild, -1)
    end
    local data = self.model:getCurrentNodeData()
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_edit, data.id)
    self:CloseUI()
    local reportStr = string.format("%s_0_0", GetS(101024))
    GetInst("UIEditorFunction"):AddNodeStandReportEvent(reportStr)
  elseif type == UICOMPONENT_INPUT then
    if self.callback then
      self.callback(type, GetS(4767), isAddChild, -1)
    end
    local data = self.model:getCurrentNodeData()
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_edit, data.id)
    self:CloseUI()
    local reportStr = string.format("%s_0_0", GetS(100970))
    GetInst("UIEditorFunction"):AddNodeStandReportEvent(reportStr)
  elseif type == UICOMPONENT_BUTTON then
    self:ToggleToSelectUI(type)
  end
end

function PicSelectorController:escKeyboardTouch()
  self:CloseUI()
  return true
end

function PicSelectorController:RefreshSelectorNode()
  if self.components.selectorNode then
    self.components.selectorNode:RefreshLeftListForUpload()
  end
end

function PicSelectorController:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.refresh_pic_selector] = function(eventName, param)
      self:RefreshSelectorNode()
    end
  }
  return switch
end
