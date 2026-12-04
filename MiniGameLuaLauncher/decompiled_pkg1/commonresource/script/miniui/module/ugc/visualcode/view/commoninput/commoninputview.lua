local commonInputView = Class("commonInputView", ClassList.UIBaseView)

function commonInputView:Create(param)
  return ClassList.commonInputView.new(param)
end

function commonInputView:Init(param)
  self.super:Init(param)
end

function commonInputView:InitView()
  self.widgets.inputBar = self.root:getChild("input")
  self.btnStatus = true
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip)
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
end

function commonInputView:ChangeBtnStatus(isOk)
  if isOk == self.btnStatus then
    return
  end
  if isOk then
    self.widgets.okBtn:setIcon("ui://ugc_visualcode/btnOkbg1")
    self.widgets.okBtn:setTitleColor({
      r = 255,
      g = 255,
      b = 255
    })
  else
    self.widgets.okBtn:setIcon("ui://ugc_visualcode/btnOkbg2")
    self.widgets.okBtn:setTitleColor({
      r = 125,
      g = 125,
      b = 125
    })
  end
  self.btnStatus = isOk
end
