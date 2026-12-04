local shortcut_SelectViewView = Class("shortcut_SelectViewView", ClassList.UIBaseView)

function shortcut_SelectViewView:Create(param)
  return ClassList.shortcut_SelectViewView.new(param)
end

function shortcut_SelectViewView:Init(param)
  self.super:Init(param)
end

function shortcut_SelectViewView:InitView()
end

function shortcut_SelectViewView:ContentListItemRenderer(obj, info, index)
  local item = tolua.cast(obj, "miniui.GButton")
  local title = item:getChild("title")
  local title_tips = item:getChild("title_tips")
  local str = TransferStrToEmoji(GetS(info))
  title:setText(str)
  if GetClientInfo():isPC() then
    title_tips:setVisible(true)
    local altIndex = index
    if altIndex == 10 then
      altIndex = 0
    end
    title_tips:setText("alt+" .. altIndex)
  else
    title_tips:setVisible(false)
  end
end
