local main_player_freeAutoGen = Class("main_player_freeAutoGen", ClassList.MiniUICommonNodeClass)
local main_player_freeCtrl, main_player_freeModel, main_player_freeView = GetInst("MiniUIManager"):GetMVC("main_player_freeAutoGen")

function main_player_freeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_player_freeAutoGen", {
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
  self.curViewMode = CurMainPlayer:getViewMode()
  if getglobal("UIHideFrameScreenshotBtn") then
    self.ScreenshotBtnVisible = getglobal("UIHideFrameScreenshotBtn"):IsShown()
  end
  if getglobal("UIHideFrameExitBtn") then
    self.ExitBtnVisible = getglobal("UIHideFrameExitBtn"):IsShown()
  end
end

function main_player_freeAutoGen:setScreenExitVisible(enter)
  if enter then
    if getglobal("UIHideFrameScreenshotBtn") then
      getglobal("UIHideFrameScreenshotBtn"):Hide()
    end
    if getglobal("UIHideFrameExitBtn") then
      getglobal("UIHideFrameExitBtn"):Hide()
    end
  else
    if getglobal("UIHideFrameScreenshotBtn") then
      if self.ScreenshotBtnVisible then
        getglobal("UIHideFrameScreenshotBtn"):Show()
      else
        getglobal("UIHideFrameScreenshotBtn"):Hide()
      end
    end
    if getglobal("UIHideFrameExitBtn") then
      if self.ExitBtnVisible then
        getglobal("UIHideFrameExitBtn"):Show()
      else
        getglobal("UIHideFrameExitBtn"):Hide()
      end
    end
  end
end

function main_player_freeAutoGen:onShow()
  self.ctrl:Refresh()
  g_MusicItemLogical:setMusicOpenView(true)
  HideAllUI()
  self.developerViewShow = GetInst("MiniUIManager"):IsShown("DeveloperUIRoot")
  if self.developerViewShow then
    GetInst("MiniUIManager"):HideUI("DeveloperUIRoot")
  end
  self:setScreenExitVisible(true)
end

function main_player_freeAutoGen:onHide()
  self.ctrl:Reset()
  UnhideAllUI()
  if self.curViewMode then
    CurMainPlayer:setViewMode(self.curViewMode)
  end
  g_MusicItemLogical:setMusicOpenView(false)
  self:setScreenExitVisible(false)
  if self.developerViewShow then
    GetInst("MiniUIManager"):ShowUI("DeveloperUIRoot")
  end
end

function main_player_freeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  UnhideAllUI()
  self:setScreenExitVisible(false)
  if self.curViewMode then
    CurMainPlayer:setViewMode(self.curViewMode)
  end
  g_MusicItemLogical:setMusicOpenView(false)
  self.ctrl:onClose()
  if self.developerViewShow then
    GetInst("MiniUIManager"):ShowUI("DeveloperUIRoot")
  end
end

function main_player_freeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameCloseButton, UIEventType_Click, function(obj, context)
    if self.FrameCloseButtonClick then
      self:FrameCloseButtonClick(obj, context)
    end
  end)
end

function main_player_freeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameCloseButton = self.root:getChild("closeButton")
  self.widgets.n28 = self.root:getChild("n28")
  self.widgets.tipTxt = self.root:getChild("n23")
  self.widgets.tip = self.root:getChild("n24")
  self.widgets.listview = self.root:getChild("n20")
  self.widgets.listview:setNumItems(0)
  self.widgets.n11 = self.root:getChild("n11")
  self.widgets.n6 = self.root:getChild("n6")
  self.widgets.n7 = self.root:getChild("n7")
  self.widgets.n8 = self.root:getChild("n8")
end
