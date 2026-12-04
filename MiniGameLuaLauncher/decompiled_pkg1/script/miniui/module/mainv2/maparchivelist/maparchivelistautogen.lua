local MapArchiveListAutoGen = Class("MapArchiveListAutoGen", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MapArchiveListAutoGen")
local MapArchiveListCtrl, MapArchiveListModel, MapArchiveListView = GetInst("MiniUIManager"):GetMVC("MapArchiveListAutoGen")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugMapArchiveLog("error MapArchiveListAutoGen handler function is nil")
      end
    end
  end
end

function MapArchiveListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapArchiveListAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = true
  self.enableEscapeClose = true
end

function MapArchiveListAutoGen:onShow()
  GetInst("ReportPathMgr"):SetSceneId(4)
  local guide_condition = GetInst("GuideCondition")
  local guide_config = GetInst("GuideConfig")
  if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
    guide_condition:SetViewPageTimes(GuidePage.MyWorlds)
  end
  local inst = GetInst("OverseaGuideMgr")
  if inst then
    inst:CheckGuideState()
    inst:CheckGuideMapProgress()
  end
  self.ctrl:Refresh(true)
  self.ctrl:OnShow()
end

function MapArchiveListAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function MapArchiveListAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapArchiveListAutoGen:onEscapeClose()
  self.ctrl:Close_OnClick()
end

function MapArchiveListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bgimage = self.root:getChild("bgimage")
  self.widgets.MapList = self.root:getChild("MapList")
  self.widgets.CreateWorldBtn = self.root:getChild("CreateWorldBtn")
  self.widgets.MapDetail = self.root:getChild("MapDetail")
  self.widgets.CloseBtn = self.root:getChild("CloseBtn")
  self.widgets.TopTagsList = self.root:getChild("TopTagsList")
  self.widgets.touchMask = self.root:getChild("touchMask")
  self.widgets.txt_empty = self.root:getChild("txt_empty")
  self.widgets.MapDetailArea = self.root:getChild("MapDetailArea")
  self.guideTarget.CreateWorld = self.widgets.CreateWorldBtn
end

function MapArchiveListCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
  MiniUIEventDispatcher:addEventListener(widgets.CloseBtn, UIEventType_Click, handler(self, self.Close_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.CreateWorldBtn, UIEventType_Click, handler(self, self.CreateNewWorld_OnClick))
  MiniUIComponents:setCallbackWithCaller(widgets.TopTagsList, "GList.itemRenderer", self.TopTagsListItemRenderer, self)
  MiniUIComponents:setCallbackWithCaller(widgets.MapList, "GList.itemRenderer", self.MapListItemRenderer, self)
  MiniUIEventDispatcher:addEventListener(widgets.MapList, UIEventType_ClickItem, handler(self, self.OnMapCellClick))
  MiniUIEventDispatcher:addEventListener(widgets.touchMask, UIEventType_Click, handler(self, self.TouchMask_OnClick))
end
