local PaletteFrameAutoGen = Class("PaletteFrameAutoGen", ClassList.MiniUICommonNodeClass)
local PaletteFrameCtrl, PaletteFrameModel, PaletteFrameView = GetInst("MiniUIManager"):GetMVC("PaletteFrameAutoGen")

function PaletteFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PaletteFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function PaletteFrameAutoGen:onShow()
  if ClientCurGame and ClientCurGame.setOperateUI and self.ctrl.model:GetOperateUI() == 0 then
    ClientCurGame:setOperateUI(true)
    self.ctrl.model:IncreaseOperateUI()
  end
  self.ctrl:Refresh()
end

function PaletteFrameAutoGen:onHide()
  if ClientCurGame and ClientCurGame.setOperateUI and self.ctrl.model:GetOperateUI() == 1 then
    ClientCurGame:setOperateUI(false)
    self.ctrl.model:DecreaseOperateUI()
  end
  self.ctrl:Reset()
end

function PaletteFrameAutoGen:onRemove()
  if ClientCurGame and ClientCurGame.setOperateUI and self.ctrl.model:GetOperateUI() == 1 then
    ClientCurGame:setOperateUI(false)
    self.ctrl.model:DecreaseOperateUI()
  end
  self.ctrl:RemoveUIEvents()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PaletteFrameCtrl:RegisterUIEvents()
  self.keyCloseBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.keySaveBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_saveBtn, UIEventType_Click, function(obj, context)
    if self.SaveBtnClicked then
      self:SaveBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.m_colorList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.ColorListItemRenderer then
      self.view:ColorListItemRenderer(comp, idx, obj)
    end
  end)
  self.keyColorListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_colorList, UIEventType_ClickItem, function(obj, context)
    if self.ColorListClickItem then
      self:ColorListClickItem(obj, context)
    end
  end)
  self.keyColorListRightClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_colorList, UIEventType_RightClickItem, function(obj, context)
    if self.ColorListClickItem then
      self:ColorListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.m_historyColorList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.HistoryListItemRenderer then
      self.view:HistoryListItemRenderer(comp, idx, obj)
    end
  end)
  self.keyHistoryListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_historyColorList, UIEventType_ClickItem, function(obj, context)
    if self.HistoryListClickItem then
      self:HistoryListClickItem(obj, context)
    end
  end)
  self.keyHistoryListRightClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_historyColorList, UIEventType_RightClickItem, function(obj, context)
    if self.HistoryListClickItem then
      self:HistoryListClickItem(obj, context)
    end
  end)
end

function PaletteFrameCtrl:RemoveUIEvents()
  if self.keyCloseBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_closeBtn, self.keyCloseBtn)
    self.keyCloseBtn = nil
  end
  if self.keySaveBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_saveBtn, self.keySaveBtn)
    self.keySaveBtn = nil
  end
  if self.keyColorListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_colorList, self.keyColorListClickItem)
    self.keyColorListClickItem = nil
  end
  if self.keyColorListRightClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_colorList, self.keyColorListRightClickItem)
    self.keyColorListRightClickItem = nil
  end
  if self.keyHistoryListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_historyColorList, self.keyHistoryListClickItem)
    self.keyHistoryListClickItem = nil
  end
  if self.keyHistoryListRightClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_historyColorList, self.keyHistoryListRightClickItem)
    self.keyHistoryListRightClickItem = nil
  end
end

function PaletteFrameView:GetHandleNodes()
  self.m_mainFrame = self.root:getChild("mainFrame")
  self.m_titleNode = self.m_mainFrame:getChild("titleNode")
  self.m_closeBtn = self.m_titleNode:getChild("btn")
  self.m_colorList = self.m_mainFrame:getChild("colorList")
  self.m_currentColorNode = self.m_mainFrame:getChild("currentColorNode")
  self.m_curNormalColor = self.m_currentColorNode:getChild("normalColor")
  self.m_curMultiColor = self.m_currentColorNode:getChild("multiColor")
  self.m_historyColorNode = self.m_mainFrame:getChild("historyColorNode")
  self.m_historyColorList = self.m_historyColorNode:getChild("list")
  self.m_saveBtn = self.m_mainFrame:getChild("saveBtn")
end
