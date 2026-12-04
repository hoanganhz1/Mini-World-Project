local raceContributionMainCtrl = Class("raceContributionMainCtrl", ClassList.UIBaseCtrl)

function raceContributionMainCtrl:Create(param)
  return ClassList.raceContributionMainCtrl.new(param)
end

function raceContributionMainCtrl:Init(param)
  self.super:Init(param)
end

function raceContributionMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function raceContributionMainCtrl:Refresh()
  self.super:Refresh()
  self.view:refreshUiByData()
end

function raceContributionMainCtrl:Reset()
  self.super:Reset()
end

function raceContributionMainCtrl:FGUIHandleEvent(eventName)
end

function raceContributionMainCtrl:M_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("raceContributionMainAutoGen")
end

function raceContributionMainCtrl:M_contentSpreadBtnClick(obj, context)
  self.view:spreadOtherContributionWorks()
end

function raceContributionMainCtrl:M_contentAddCutImageBtnClick(obj, context)
  self.view:addCutImage()
end

function raceContributionMainCtrl:M_joinMacthClick(obj, context)
  self.view:joinMacthWork()
end
