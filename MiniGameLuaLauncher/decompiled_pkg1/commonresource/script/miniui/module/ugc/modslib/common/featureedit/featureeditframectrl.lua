local FeatureEditFrameCtrl = ClassEx("FeatureEditFrameCtrl", ClassList.UIBaseCtrl)

function FeatureEditFrameCtrl:Create(param)
  return ClassList.FeatureEditFrameCtrl.new(param)
end

function FeatureEditFrameCtrl:Init(param)
  self.define.maxOptionNum = 20
  self.define.titleId = 6302
  self.define.ComponentType = {
    Option = 1,
    Slider = 2,
    Switch = 3,
    Selection = 4,
    Line = 5
  }
  self.enableEscapeClose = true
end

function FeatureEditFrameCtrl:Start()
end

function FeatureEditFrameCtrl:Refresh()
  self.view:SetTitle(self.define.titleId)
  self.model:SetParam()
  self.view:InitUI(self.model)
  self:RefreshByParam()
end

function FeatureEditFrameCtrl:RefreshByParam()
  self.view:UpdateByParam()
  self.view:SetDealMsg(false)
end

function FeatureEditFrameCtrl:Reset()
  self.view:SetDealMsg(true)
end

function FeatureEditFrameCtrl:IsEditEquip()
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    return true
  end
  return false
end

function FeatureEditFrameCtrl:CloseBtnClicked(isClear)
  if isClear then
    self.model:ClearUIWidget()
  end
  GetInst("MiniUIManager"):CloseUI("FeatureEditFrameAutoGen")
end

function FeatureEditFrameCtrl:DeleteBtnClicked()
  self.model:DeleteFeature()
  GetInst("SingleEditorFrameManager"):GetCtrl():UpdateNewSingleEditorActorFeatureCtrl()
  CurEditFeatureParamIndex = -1
  self:CloseBtnClicked()
end

function FeatureEditFrameCtrl:ConfirmBtnClicked()
  self.model:ConfirmFeature()
  GetInst("SingleEditorFrameManager"):GetCtrl():UpdateNewSingleEditorActorFeatureCtrl()
  CurEditFeatureParamIndex = -1
  self:CloseBtnClicked()
end

function FeatureEditFrameCtrl:UpdateByParam()
  self.view:UpdateByParam()
end
