local MiniClubAwardSetView = Class("MiniClubAwardSetView", ClassList.UIBaseView)

function MiniClubAwardSetView:Create(param)
  return ClassList.MiniClubAwardSetView.new(param)
end

function MiniClubAwardSetView:Init(param)
end

function MiniClubAwardSetView:InitUI(data)
  self.widgets.awardWay:setSelectedIndex(data.awardWay)
  if data.ranking then
    self.widgets.condRank:setSelectedIndex(data.ranking)
  end
  if data.score then
    self.widgets.condScore:setText(data.score)
  end
  self:ShowAward(data.awardId)
end

function MiniClubAwardSetView:ShowAward(awardId)
  if awardId then
    local texture = MiniuiGetItemIconTexture(awardId)
    self.widgets.awardItem:getChild("award_img"):setTexture(texture)
  else
    self.widgets.awardItem:getChild("award_img"):setURL("items/unknown.png")
  end
end
