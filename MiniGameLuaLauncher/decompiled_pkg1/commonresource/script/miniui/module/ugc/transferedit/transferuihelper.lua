local transferUIHelper = ClassEx("transferUIHelper")
local instance

function transferUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.transferUIHelper.instance()
  end
  return instance
end

function transferUIHelper:AddTipsText(parent, relativelyNode, text, height)
  if not (parent and text) or not relativelyNode then
    return
  end
  local pos = relativelyNode:getPosition()
  local size = relativelyNode:getSize()
  UIPackage:addPackage("miniui/miniworld/ugc_transferEdit")
  local component = UIPackage:createObject("ugc_transferEdit", "TipsCompoent")
  local lblTips = component:getChild("text")
  lblTips:setText(text)
  height = height or 68
  component:setSize(248, height)
  component:setPosition(pos.x + size.width, pos.y)
  parent:addChild(component)
  component:setName("RichTextTips")
end

function transferUIHelper:DeleteTipsText(parent)
  if not parent then
    return
  end
  local component = parent:getChild("RichTextTips")
  if component then
    component:removeFromParent()
  end
end

function transferUIHelper:DeleteTipsTextBySelf(component)
  if not component then
    return
  end
  component:removeFromParent()
end

return transferUIHelper
