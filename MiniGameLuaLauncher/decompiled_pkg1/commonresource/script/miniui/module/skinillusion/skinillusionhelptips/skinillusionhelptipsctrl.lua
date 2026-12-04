local SkinIllusionHelpTipsCtrl = Class("SkinIllusionHelpTipsCtrl", ClassList.UIBaseCtrl)

function SkinIllusionHelpTipsCtrl:Create(param)
  return ClassList.SkinIllusionHelpTipsCtrl.new(param)
end

function SkinIllusionHelpTipsCtrl:Init(param)
  self.super:Init(param)
end

function SkinIllusionHelpTipsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SkinIllusionHelpTipsCtrl:Refresh()
  self.super:Refresh()
end

function SkinIllusionHelpTipsCtrl:Reset()
  self.super:Reset()
end

function SkinIllusionHelpTipsCtrl:FGUIHandleEvent(eventName)
end

function SkinIllusionHelpTipsCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("SkinIllusionHelpTipsAutoGen")
end
