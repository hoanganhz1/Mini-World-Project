local DeveloperModeSetCtrl = Class("DeveloperModeSetCtrl", ClassList.UIBaseCtrl)

function DeveloperModeSetCtrl:Create(param)
  return ClassList.DeveloperModeSetCtrl.new(param)
end

function DeveloperModeSetCtrl:Init(param)
  self.define.tabs = {
    {
      clientID = 1,
      title = GetS(20113),
      MVCName = "DeveloperQuickEntry"
    }
  }
  self.define.tabType = {none = 0, quickEntry = 1}
end

function DeveloperModeSetCtrl:Start()
  self.view:InitTitle()
  UITemplateBaseFuncMgr:registerFunc("DeveloperModeSetCloseBtn", function()
    self:CloseBtnOnClicked()
  end)
  self.view:InitTabs()
end

function DeveloperModeSetCtrl:Refresh()
  local tabType = 1
  self:TabBtnClicked(tabType)
end

function DeveloperModeSetCtrl:Reset()
end

function DeveloperModeSetCtrl:TabBtnClicked(tabType)
  local clickTabType = tabType or this:GetClientID()
  local lastSelectTabType = self.model:GetTabType()
  if clickTabType ~= lastSelectTabType then
    self.view:UpdateTabs(clickTabType)
    self:OpenFrameByTabType(clickTabType, lastSelectTabType)
  end
end

function DeveloperModeSetCtrl:CloseBtnOnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local selectTabType = self.model:GetTabType()
  self:CloseFrameByTabType(selectTabType)
  self.model:SetTabType(0)
end

function DeveloperModeSetCtrl:CloseFrameByTabType(selectTabType)
  if self.define.tabs[selectTabType] and self.define.tabs[selectTabType].MVCName then
    GetInst("UIManager"):Close(self.define.tabs[selectTabType].MVCName)
  end
end

function DeveloperModeSetCtrl:OpenFrameByTabType(clickTabType, lastSelectTabType)
  self:CloseFrameByTabType(lastSelectTabType)
  self.model:SetTabType(clickTabType)
  GetInst("UIManager"):Open(self.define.tabs[clickTabType].MVCName)
end

function DeveloperModeSetCtrl:OpenCreatorWiki()
  local url = ClientUrl:GetUrlString("HttpDeveloperCollege", "?openBrowser=2&portrait=1")
  open_http_link(url, "posting")
end

function OpenDeveloperModeSetFrame()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(50211))
    return
  end
  if getglobal("GongNengFrame"):IsShown() then
    GetInst("UIManager"):Open("DeveloperModeSet")
  end
end
