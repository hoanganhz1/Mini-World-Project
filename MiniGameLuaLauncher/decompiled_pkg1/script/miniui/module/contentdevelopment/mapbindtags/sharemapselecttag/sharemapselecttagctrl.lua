local ShareMapSelectTagCtrl = Class("ShareMapSelectTagCtrl", ClassList.UIBaseCtrl)

function ShareMapSelectTagCtrl:Create(param)
  return ClassList.ShareMapSelectTagCtrl.new(param)
end

function ShareMapSelectTagCtrl:Init(param)
  self.super:Init(param)
end

function ShareMapSelectTagCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ShareMapSelectTagCtrl:Refresh()
  self.super:Refresh()
  self.model:Refresh()
  self.view:InitTagPool(self.model:GetTagPoolData(), self.PoolTagClicked, self)
  self.view:InitRule(self.model:GetMaxLimit())
  self.view:RefreshSelectedTag(self.model:GetSelectedData(), self.SelectedTagClick, self.AddCutomTagClick, self)
end

function ShareMapSelectTagCtrl:Reset()
  self.super:Reset()
end

function ShareMapSelectTagCtrl:Remove()
  self.super:Reset()
end

function ShareMapSelectTagCtrl:FGUIHandleEvent(eventName)
end

function ShareMapSelectTagCtrl:CloseTouchObjClick()
  GetInst("MiniUIManager"):CloseUI("ShareMapSelectTagAutoGen")
end

function ShareMapSelectTagCtrl:InputAddClick()
  if self.model:IsSelectedFull() then
    ShowGameTipsWithoutFilter(GetS(28954))
    return
  end
  local text = self.view:GetInputText()
  if text == "" then
    ShowGameTipsWithoutFilter(GetS(28955))
    return
  end
  if DefMgr:checkFilterString(text) or FilterMgr.GetFilterScore(text) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    return
  end
  local info = {content = text}
  if self.model:GetTagSelected(info) then
    ShowGameTipsWithoutFilter(GetS(28965))
    return
  end
  
  local function callback(ret)
    if ret and CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
      self:SetTagSelected(info, true)
    else
      ShowGameTipsWithoutFilter(GetS(28973))
    end
  end
  
  local param = {}
  param.content = text
  param.worldtype = self.model:GetCurMapWorldType()
  param.createtime = self.model:GetCurMapCreateTime()
  GetInst("MapBindTagsInterface"):ReqCheckContentList(param, callback)
end

function ShareMapSelectTagCtrl:InputEditLostFocus()
  self.view:InputEditLostFocus()
end

function ShareMapSelectTagCtrl:RuleTouchObjClick()
  self.view:ShowRuleView(true)
end

function ShareMapSelectTagCtrl:CloseRuleTouchObjClick()
  self.view:ShowRuleView(false)
end

function ShareMapSelectTagCtrl:SureBtnClick()
  local cb = self.model:GetSureCallBack()
  cb(self.model:GetSureSelectedData())
  GetInst("MiniUIManager"):CloseUI("ShareMapSelectTagAutoGen")
end

function ShareMapSelectTagCtrl:SelectedTagClick(tagInfo)
  self:SetTagSelected(tagInfo, false)
  if self.model:SetTagSelected(tagInfo, false) then
    self.view:RefreshSelectedTag(self.model:GetSelectedData(), self.SelectedTagClick, self.AddCutomTagClick, self)
    self.view:SetPoolTagSelected(tagInfo, false)
  end
end

function ShareMapSelectTagCtrl:AddCutomTagClick()
  if self.model:IsSelectedFull() then
    ShowGameTipsWithoutFilter(GetS(28954))
    return
  end
  self.view:ShowInputMode(true)
end

function ShareMapSelectTagCtrl:PoolTagClicked(tagInfo)
  local isSelected, lastActive = self.model:GetTagSelected(tagInfo)
  if lastActive then
    self:SetTagSelected(lastActive, false)
  end
  self:SetTagSelected(tagInfo, not isSelected)
end

function ShareMapSelectTagCtrl:SetTagSelected(tagInfo, selected)
  if self.model:SetTagSelected(tagInfo, selected) then
    self.view:RefreshSelectedTag(self.model:GetSelectedData(), self.SelectedTagClick, self.AddCutomTagClick, self)
    self.view:SetPoolTagSelected(tagInfo, selected)
    self.view:ShowInputMode(false)
  end
end
