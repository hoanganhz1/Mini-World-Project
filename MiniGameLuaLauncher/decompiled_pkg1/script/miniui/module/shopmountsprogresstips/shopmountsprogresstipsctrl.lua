local shopMountsProgressTipsCtrl = Class("shopMountsProgressTipsCtrl", ClassList.UIBaseCtrl)

function shopMountsProgressTipsCtrl:Create(param)
  return ClassList.shopMountsProgressTipsCtrl.new(param)
end

function shopMountsProgressTipsCtrl:Init(param)
  self.super:Init(param)
  self.mountsId = param.mountsId
  self.mountsNum = param.mountsNum
  self.mountsAddNum = param.mountsAddNum
end

function shopMountsProgressTipsCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5100)
  self.view.root:makeFullScreen()
end

function shopMountsProgressTipsCtrl:Refresh()
  self.super:Refresh()
  local horseId = self.mountsId
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  horseId = level == -1 and horseId + 1 or horseId + level + 1
  self.view:showMountsInfo(horseId, self.mountsNum, self.mountsAddNum)
end

function shopMountsProgressTipsCtrl:Reset()
  self.super:Reset()
  self.view:ReleaseHorseActor()
end

function shopMountsProgressTipsCtrl:FGUIHandleEvent(eventName)
end

function shopMountsProgressTipsCtrl:SureBtnClick()
  GetInst("MiniUIManager"):CloseUI("shopMountsProgressTipsAutoGen", true)
end
