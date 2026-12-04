local MiniUILoginTipsView = Class("MiniUILoginTipsView", ClassList.UIBaseView)

function MiniUILoginTipsView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUILoginTipsView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.text_title = self.root:getChild("title1")
  widgets.text_title2 = self.root:getChild("title2")
  widgets.text_content_0 = self.root:getChild("n99")
  widgets.text_content_1 = self.root:getChild("n114")
  widgets.text_content_2 = self.root:getChild("n98")
  widgets.text_content_3 = self.root:getChild("n119")
  widgets.btn_yes_0 = self.root:getChild("n96")
  widgets.btn_yes_1 = self.root:getChild("n113")
  widgets.btn_yes_2 = self.root:getChild("n115")
  widgets.btn_yes_3 = self.root:getChild("n118")
  widgets.btn_no_0 = self.root:getChild("n97")
  widgets.btn_no_2 = self.root:getChild("n116")
  self.controller = self.root:getController("c1")
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(9000)
end

function MiniUILoginTipsView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(9000)
end

function MiniUILoginTipsView:OnShow()
end

function MiniUILoginTipsView:UpdatePopupView(title, content, okBtnStr, noBtnStr, bSingleBtn, bCustom)
  if bCustom then
    if bSingleBtn then
      self:SetControllerIndex(1)
    else
      self:SetControllerIndex(0)
    end
  elseif bSingleBtn then
    self:SetControllerIndex(3)
  else
    self:SetControllerIndex(2)
  end
  if content then
    self.widgets.text_content_0:setText(content)
    self.widgets.text_content_1:setText(content)
    self.widgets.text_content_2:setText(content)
    local ubbStr = GenerateUBBStr(content)
    self.widgets.text_content_3:setText(ubbStr)
  end
  if title then
    self.widgets.text_title:setText(title)
    self.widgets.text_title2:setText(title)
  end
  if okBtnStr then
    self.widgets.btn_yes_0:setText(okBtnStr)
    self.widgets.btn_yes_1:setText(okBtnStr)
    self.widgets.btn_yes_2:setText(okBtnStr)
    self.widgets.btn_yes_3:setText(okBtnStr)
  end
  if noBtnStr then
    self.widgets.btn_no_0:setText(noBtnStr)
    self.widgets.btn_no_2:setText(noBtnStr)
  end
end

function MiniUILoginTipsView:SetControllerIndex(idx)
  idx = idx or 1
  self.controller:setSelectedIndex(idx)
end
