local Time_limited_giftView = Class("Time_limited_giftView", ClassList.UIBaseView)

function Time_limited_giftView:Create(param)
  return ClassList.Time_limited_giftView.new(param)
end

function Time_limited_giftView:Init(param)
  self.super:Init(param)
end

function Time_limited_giftView:InitView()
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_weekend.jpg")
  print("Time_limited_giftView:InitView")
  print("self.widgets.n_img_weekend_title", self.widgets.n_img_weekend_title)
  if self.widgets.n_img_weekend_title then
    local imgName = "img_weekend_title_" .. tostring(get_game_lang())
    self.widgets.n_img_weekend_title:setIcon("ui://activityPopup_weekend/Popup_weekend/" .. imgName)
  end
  print("Time_limited_giftView:InitView universe")
  self.widgets.text_weekend_open:setText(GetS(1000610))
  self:TextEscapeCharConvert(self.widgets.Title_info06_1)
  self:TextEscapeCharConvert(self.widgets.Title_info06_2)
  if get_game_env() == 11 then
    self.widgets.btn_debug_help:setVisible(true)
  end
end

function Time_limited_giftView:TextEscapeCharConvert(obj)
  local text = tolua.cast(obj, "miniui.GComponent")
  local str = GetS(1000238)
  str = string.gsub(str, "\\n", "\n")
  text:setText(str)
end
