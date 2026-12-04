local PcAdvertisementCtrl = Class("PcAdvertisementCtrl", ClassList.UIBaseCtrl)

function PcAdvertisementCtrl:Create(param)
  return ClassList.PcAdvertisementCtrl.new(param)
end

function PcAdvertisementCtrl:Init(param)
  self.canUseCef3 = gFunc_IsCef3CanUse()
end

function PcAdvertisementCtrl:Start()
  if not GetInst("BrowserReferenceHandle"):HasInitCefBrowser() then
    GetInst("BrowserReferenceHandle"):InitCefBrowser()
  end
end

function PcAdvertisementCtrl:Refresh()
  if not self.canUseCef3 then
    return
  end
  if not GetInst("BrowserReferenceHandle"):HasInitCefBrowser() then
    GetInst("BrowserReferenceHandle"):InitCefBrowser()
  else
    self.param.from = self.model:GetIncomingParam().from
    self.view.webFrame:SetForbidInnerLinkFlag(true)
    self.view:Refresh(self.param.from)
  end
end

function PcAdvertisementCtrl:Reset()
  if self.param.from == "activity" then
    local position_id = 10
    if IsAdUseNewLogic(position_id) then
      GetInst("AdService"):Ad_Finish(position_id)
    else
      threadpool:work(function()
        AccountManager:ad_finish(10)
      end)
      StatisticsAD("finish", 10)
    end
  elseif self.param.from == "trigger" then
    PcTriggerAdFinish(106)
  end
end

function PcAdvertisementCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function PcAdvertisementCtrl:CloseBtnClicked()
  self.view.webFrame:SetForbidInnerLinkFlag(false)
  self.view.webFrame:Hide()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PcAdvertisementCtrl:OnBrowserCreated()
  if not self.canUseCef3 then
    self.canUseCef3 = true
  end
  local from = self.param.from
  self.view:Refresh(from)
end

function PcAdvertisementCtrl:OnFullClickClose()
  local cFrame = this
  if cFrame ~= self.view.webFrame then
    self:CloseBtnClicked()
  end
end
