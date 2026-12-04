local FeedbackView = Class("FeedbackView", ClassList.UIBaseView)

function FeedbackView:Create(param)
  return ClassList.FeedbackView.new(param)
end

function FeedbackView:Init(param)
end

function FeedbackView:Refresh()
end

function FeedbackView:InitEntry(list)
  if not list or list == {} then
    return
  end
  for i = 1, #list do
    local tickBtn = UIFrameMgr:CreateFrameByTemplate("Button", "FeedbackTickedBtn" .. i, "FeedbackTickTemplate", "Feedback")
    tickBtn:SetClientID(i)
    if i ~= 1 then
      if i % 3 ~= 1 then
        tickBtn:SetPoint("left", "FeedbackTickedBtn" .. i - 1, "left", 320, 0)
      else
        tickBtn:SetPoint("top", "FeedbackTickedBtn" .. i - 3, "bottom", 0, 28)
      end
    else
      tickBtn:SetPoint("topleft", "FeedbackLine", "topleft", 8, 25)
    end
    local name = getglobal("FeedbackTickedBtn" .. i .. "Name")
    name:SetText(list[i].name)
  end
end

function FeedbackView:UpdateTickBtn(list, id)
  for i = 1, #list do
    local tickBtn = getglobal("FeedbackTickedBtn" .. i)
    local tick = getglobal("FeedbackTickedBtn" .. i .. "Tick")
    if id and id == i then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function FeedbackView:UpdateContent(id)
  local hint = getglobal("FeedbackContextEditHint")
  local edit = getglobal("FeedbackContextEdit")
  local emailHint = getglobal("FeedbackEmailEditHint")
  local emailEdit = getglobal("FeedbackEmailEdit")
  emailHint:Show()
  emailEdit:SetText("")
  if id == self.define.tickType.TRIGGER then
    edit:SetText(GetS(35812))
    hint:Hide()
  elseif id == self.define.tickType.RECHARGE then
    edit:SetText(GetS(35811))
    hint:Hide()
  elseif id == self.define.tickType.BUGQUST then
    edit:SetText(GetS(35821))
    hint:Hide()
  else
    edit:SetText("")
    hint:Show()
  end
end
