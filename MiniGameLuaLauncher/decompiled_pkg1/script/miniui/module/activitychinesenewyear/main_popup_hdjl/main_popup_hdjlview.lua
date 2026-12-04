local main_popup_hdjlView = Class("main_popup_hdjlView", ClassList.UIBaseView)

function main_popup_hdjlView:Create(param)
  return ClassList.main_popup_hdjlView.new(param)
end

function main_popup_hdjlView:Init(param)
  self.super:Init(param)
end

function main_popup_hdjlView:InitView()
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    self.widgets.itemNum:setFontSize(30)
    local confirmTitle = self.widgets.confirmBtn:getChild("title")
    local confirmTitle01 = self.widgets.confirmBtn:getChild("title_01")
    confirmTitle:setFontSize(40)
    confirmTitle01:setFontSize(40)
  end
end
