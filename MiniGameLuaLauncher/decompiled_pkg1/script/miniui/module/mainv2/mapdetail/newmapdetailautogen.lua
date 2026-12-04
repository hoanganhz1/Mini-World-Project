local NewMapDetailAutoGen = Class("NewMapDetailAutoGen", ClassList.MiniUICommonNodeClass)
F12_RELOAD("NewMapDetailAutoGen")
local NewMapDetailCtrl, NewMapDetailModel, NewMapDetailView = GetInst("MiniUIManager"):GetMVC("NewMapDetailAutoGen")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugMapArchiveLog("error NewMapDetailAutoGen handler function is nil")
      end
    end
  end
end

function NewMapDetailAutoGen:init(param)
  DebugMapArchiveLog("NewMapDetailAutoGen:init")
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewMapDetailAutoGen", {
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
end

function NewMapDetailAutoGen:onShow()
  DebugMapArchiveLog("NewMapDetailAutoGen:onShow")
  self.ctrl:Refresh()
end

function NewMapDetailAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function NewMapDetailAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewMapDetailView:GetHandleNodes()
  self.root:center(false)
  self.widgets = {}
  self.widgets.settingBtn = self.root:getChild("SettingBtn")
  self.widgets.multiplayerBtn = self.root:getChild("MultiplayerBtn")
  self.widgets.continueBtn = self.root:getChild("ContinueBtn")
  self.widgets.continueBtn2 = self.root:getChild("ContinueBtn2")
  self.widgets.downloadBtn = self.root:getChild("DownloadBtn")
  self.widgets.copyBtn = self.root:getChild("CopyBtn")
  self.widgets.VideoEditBtn = self.root:getChild("VideoEditBtn")
  self.widgets.TagName = self.root:getChild("TagName")
  self.widgets.TagBg = self.root:getChild("TagBg")
  self.widgets.MapDescTitle = self.root:getChild("MapDescTitle")
  self.widgets.PlayedTimeTitle = self.root:getChild("PlayedTimeTitle")
  self.widgets.LastTimeTitle = self.root:getChild("LastTimeTitle")
  self.widgets.headFrame = self.root:getChild("headFrame")
  self.widgets.headpos = self.root:getChild("headpos")
  self.headIcon = tolua.cast(self.widgets.headpos, "miniui.GLoader")
  self.headFrame = tolua.cast(self.widgets.headFrame, "miniui.GLoader")
  self.widgets.MapControlListView = self.root:getChild("MapControlListView")
  self.widgets.MapControlList = self.widgets.MapControlListView:getChild("list")
  self.widgets.touchMask = tolua.cast(self.root:getChild("touchMask"), "miniui.GLoader")
  self.widgets.ScrollTextView = self.root:getChild("ScrollTextView")
  self.widgets.ScrollTextCell = self.widgets.ScrollTextView:getChildAt(0)
  self.widgets.ScrollText = self.widgets.ScrollTextCell:getChild("Text")
end

function NewMapDetailCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
  MiniUIEventDispatcher:addEventListener(widgets.settingBtn, UIEventType_Click, handler(self, self.SettingBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.multiplayerBtn, UIEventType_Click, handler(self, self.MultiplayerBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.continueBtn, UIEventType_Click, handler(self, self.ContinueBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.continueBtn2, UIEventType_Click, handler(self, self.ContinueBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.downloadBtn, UIEventType_Click, handler(self, self.DownloadBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.copyBtn, UIEventType_Click, handler(self, self.CopyBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.headFrame, UIEventType_Click, handler(self, self.HeadBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.VideoEditBtn, UIEventType_Click, handler(self, self.VideoEditBtn_OnClick))
  MiniUIComponents:setCallbackWithCaller(widgets.MapControlList, "GList.itemRenderer", self.MapControlListItemRenderer, self)
  MiniUIEventDispatcher:addEventListener(widgets.MapControlList, UIEventType_ClickItem, handler(self, self.MapControlListItemOnClick))
  MiniUIEventDispatcher:addEventListener(widgets.touchMask, UIEventType_Click, handler(self, self.HideSettingPanel))
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_SizeChange, function(obj, context)
    self.view:RefitWinSize()
  end)
  MiniUIEventDispatcher:addEventListener(self.view.root, UIEventType_PositionChange, function(obj, context)
    self.view:RefitWinSize()
  end)
end
