local ResItemTipsView = ClassEx("ResItemTipsView", ClassList.UIBaseView)

function ResItemTipsView:Create(param)
  return ClassList.ResItemTipsView.new(param)
end

function ResItemTipsView:Init(param)
  self.super:Init(param)
end

function ResItemTipsView:InitView()
  self.widgets.close:setVisible(false)
end

function ResItemTipsView:SetIcon(iconUrl)
  self.widgets.icon:setIcon(iconUrl or "")
end

function ResItemTipsView:GetIcon()
  return self.widgets.icon
end

function ResItemTipsView:SetName(itemName)
  local nameStr = DefMgr:filterString(itemName or "")
  self.widgets.name:setText(nameStr or "")
end

function ResItemTipsView:SetType(itemType)
  self.widgets.type:setText(itemType or "")
end

function ResItemTipsView:SetDesc(itemDesc)
  itemDesc = GenerateUBBStr(itemDesc)
  itemDesc = DefMgr:filterString(itemDesc or "")
  self.widgets.desc:setText(itemDesc or "")
end

function ResItemTipsView:SetTipsPos(node)
  if not node then
    return
  end
  local nodeWidth = node:getWidth()
  local nodeHeight = node:getHeight()
  local width = self.root:getWidth()
  local height = self.root:getHeight()
  local pos = node:localToGlobal({x = 0, y = 0})
  local screenWidth = GetScreenWidth()
  local screenHeight = GetScreenHeight()
  local s = 0
  local res = 10
  if 0 > pos.x - width / 2 + nodeWidth / 2 then
    s = -(pos.x - width / 2 + nodeWidth / 2) + res
  elseif screenWidth < pos.x + nodeWidth / 2 + width / 2 then
    s = screenWidth - (pos.x + nodeWidth / 2 + width / 2) - res
  end
  if screenHeight < (pos.y + nodeHeight + height) * UIFrameMgr:GetScreenScale() then
    self.root:setPosition(pos.x - width / 2 + nodeWidth / 2 + s, pos.y - height)
  else
    self.root:setPosition(pos.x - width / 2 + nodeWidth / 2 + s, pos.y + nodeHeight)
  end
end

function ResItemTipsView:ShowCloseBtn()
  local isShowCloseBtn = not GetClientInfo():isPC()
  self.widgets.close:setVisible(isShowCloseBtn)
end

function ResItemTipsView:RefreshUI(data)
  if not data then
    return
  end
  self:SetName(data.name)
  self:SetType(data.type)
  self:SetDesc(data.desc)
  self:SetTipsPos(data.node)
  self:ShowCloseBtn()
end
