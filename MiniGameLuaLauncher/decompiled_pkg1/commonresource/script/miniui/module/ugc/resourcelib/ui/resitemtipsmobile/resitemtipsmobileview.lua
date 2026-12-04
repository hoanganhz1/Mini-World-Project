local ResItemTipsMobileView = Class("ResItemTipsMobileView", ClassList.UIBaseView)

function ResItemTipsMobileView:Create(param)
  return ClassList.ResItemTipsMobileView.new(param)
end

function ResItemTipsMobileView:Init(param)
  self.super:Init(param)
end

function ResItemTipsMobileView:InitView()
  self.root:makeFullScreen()
  self.widgets.tipsBtnClose:setVisible(true)
  self.widgets.icon = self.root:getChildByPath("tips.icon")
  self.widgets.name = self.root:getChildByPath("tips.name")
  self.widgets.type = self.root:getChildByPath("tips.type")
  self.widgets.desc = self.root:getChildByPath("tips.desc")
end

function ResItemTipsMobileView:SetIcon(iconUrl)
  self.widgets.icon:setIcon(iconUrl or "")
end

function ResItemTipsMobileView:GetIcon()
  return self.widgets.icon
end

function ResItemTipsMobileView:SetName(itemName)
  self.widgets.name:setText(itemName or "")
end

function ResItemTipsMobileView:SetType(itemType)
  self.widgets.type:setText(itemType or "")
end

function ResItemTipsMobileView:SetDesc(itemDesc)
  itemDesc = GenerateUBBStr(itemDesc)
  self.widgets.desc:setText(itemDesc or "")
end

function ResItemTipsMobileView:RefreshUI(data)
  if not data then
    return
  end
  self:SetName(data.name)
  self:SetType(data.type)
  self:SetDesc(data.desc)
end
