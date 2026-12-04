local MaterialLibItemTipsView = Class("MaterialLibItemTipsView", ClassList.UIBaseView)

function MaterialLibItemTipsView:Create(param)
  return ClassList.MaterialLibItemTipsView.new(param)
end

function MaterialLibItemTipsView:Init()
  self.m_contentTips = self:GetChild("ContentTips")
  self.m_itemTips = self:GetChild("ItemTips")
  self.m_icon = self:GetChild("Icon", self.m_itemTips)
  self.m_name = self:GetChild("Name", self.m_itemTips)
  self.m_typeDesc = self:GetChild("TypeDesc", self.m_itemTips)
  self.m_desc = self:GetChild("Desc", self.m_itemTips)
  self.m_closeBtn = self:GetChild("CloseBtn")
end

function MaterialLibItemTipsView:SetIcon(data)
  local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibItemDetail")
  if ctrl and ctrl.SetGridItemIcon then
    ctrl:SetGridItemIcon(self.m_icon, data)
  end
end

function MaterialLibItemTipsView:SetName(itemName)
  self.m_name:SetText(itemName or "")
end

function MaterialLibItemTipsView:SetTypeDesc(typeDesc)
  self.m_typeDesc:SetText(typeDesc or "")
end

function MaterialLibItemTipsView:SetDesc(itemDesc)
  self.m_desc:SetText(itemDesc or "", 224, 220, 202)
end

function MaterialLibItemTipsView:UpdateUI(data, parent)
  self.m_closeBtn:Hide()
  local isShowCloseBtn = not GetClientInfo():isPC()
  if data.isMore then
    self.m_contentTips:Show()
    self.m_itemTips:Hide()
    if isShowCloseBtn then
      self.m_closeBtn:SetPoint("topright", self.define.uiName, "topright", 6, 52)
      self.m_closeBtn:Show()
    end
  else
    self.m_contentTips:Hide()
    self.m_itemTips:Show()
    self:SetIcon(data)
    self:SetName(data.name)
    self:SetTypeDesc(data.typeName)
    self:SetDesc(data.desc)
    if isShowCloseBtn then
      self.m_closeBtn:SetPoint("topright", self.define.uiName, "topright", -11, 6)
      self.m_closeBtn:Show()
    end
  end
  self:SetTipsPos(parent)
end

function MaterialLibItemTipsView:SetTipsPos(parent)
  getglobal(self.define.uiName):SetPoint("bottom", parent:GetName(), "top", 0, 0)
end
