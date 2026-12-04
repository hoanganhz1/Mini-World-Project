local TemplateView = Class("TemplateView", ClassList.UIBaseView)

function TemplateView:Create(param)
  return ClassList.TemplateView.new(param)
end

function TemplateView:Init()
  self.typeBtn1 = getglobal("TemplateTypeBtn1")
  self.typeBtn2 = getglobal("TemplateTypeBtn2")
  self.panel1 = getglobal("TemplatePanel1")
  self.panel2 = getglobal("TemplatePanel2")
end

function TemplateView:UpdateSelectType(selectType)
  if selectType ~= self.define.selectTypeEnum.none then
    if selectType == self.define.selectTypeEnum.type1 then
      self:GetChild("Normal", self.typeBtn1):SetTexUV("juese_biaoqian01")
      self:GetChild("PushedBG", self.typeBtn1):SetTexUV("juese_biaoqian01")
      self:GetChild("Normal", self.typeBtn2):SetTexUV("juese_biaoqian02")
      self:GetChild("PushedBG", self.typeBtn2):SetTexUV("juese_biaoqian02")
    else
      self:GetChild("Normal", self.typeBtn1):SetTexUV("juese_biaoqian02")
      self:GetChild("PushedBG", self.typeBtn1):SetTexUV("juese_biaoqian02")
      self:GetChild("Normal", self.typeBtn2):SetTexUV("juese_biaoqian01")
      self:GetChild("PushedBG", self.typeBtn2):SetTexUV("juese_biaoqian01")
    end
  end
end

function TemplateView:UpdatePanel(selectType, data)
  if selectType ~= self.define.selectTypeEnum.none and data then
    if selectType == self.define.selectTypeEnum.type1 then
      self.panel1:Show()
      self.panel2:Hide()
      local titleText = self:GetChild("Title", self.panel1)
      if titleText and data.titles then
        titleText:SetText(data.titles[selectType])
      end
    else
      self.panel1:Hide()
      self.panel2:Show()
      local titleText = self:GetChild("Title", self.panel2)
      if titleText and data.titles then
        titleText:SetText(data.titles[selectType])
      end
    end
  end
end
