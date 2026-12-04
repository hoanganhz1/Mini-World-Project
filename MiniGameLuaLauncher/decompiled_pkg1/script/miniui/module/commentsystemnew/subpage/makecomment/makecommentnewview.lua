local MakeCommentNewView = Class("MakeCommentNewView", ClassList.UIBaseView)

function MakeCommentNewView:Create(param)
  return ClassList.MakeCommentNewView.new(param)
end

function MakeCommentNewView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3500)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MakeCommentNewView:InitUI(mapName, isAuthor)
  local pdesc = GetS(1001007, mapName)
  if isAuthor then
    pdesc = GetS(1001008, mapName)
  end
  self.widgets.youFeel:setText(pdesc)
  self.widgets.likeTgl:setSelected(false)
  self.widgets.dislikeTgl:setSelected(false)
  self.widgets.likeTgl:setVisible(false)
  self.widgets.dislikeTgl:setVisible(false)
  if not isAuthor then
    self.widgets.likeTgl:setVisible(true)
    self.widgets.dislikeTgl:setVisible(true)
    local acx = GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx")
    if acx and acx.model then
      if acx.model:GetLike() then
        self.widgets.likeTgl:setSelected(true)
      elseif acx.model:GetDislike() then
        self.widgets.dislikeTgl:setSelected(true)
      end
    end
  end
  self.widgets.submitBtn:setGrayed(true)
  self.widgets.submitBtn:setTouchable(false)
  self.widgets.choicelLbl:setWidth(720)
  if get_game_lang() == 1 then
    self.widgets.choicelLbl:setFontSize(18)
  end
  local lblStr = GetS(21795)
  if isAuthor then
    lblStr = GetS(1001004)
  end
  self.widgets.choicelLbl:setText(lblStr)
  self:RefreshVoteNum(isAuthor)
end

function MakeCommentNewView:RefreshVoteNum(isAuthor)
  if isAuthor or isAbroadEvn() then
    self.root:getChild("vote_icon"):setVisible(false)
    self.widgets.voteNum:setText("")
    self.widgets.voteBtn:setVisible(false)
  else
    self.root:getChild("vote_icon"):setVisible(true)
    self.widgets.voteBtn:setVisible(true)
    self:RefreshVoteBtn()
  end
end

function MakeCommentNewView:RefreshVoteBtn()
  local voteBtn = self.widgets.voteBtn
  voteBtn:setGrayed(true)
  voteBtn:setTouchable(false)
  voteBtn:setText(GetS(21779))
  if ArchiveWorldDesc then
    local worldid = ArchiveWorldDesc.fromowid
    if worldid == nil or worldid == 0 then
      worldid = ArchiveWorldDesc.worldid
    end
    local state = MapRewardClass:GetRewardState(worldid)
    if state == 0 then
      voteBtn:setGrayed(false)
      voteBtn:setTouchable(true)
      voteBtn:setText(GetS(21778))
    end
  end
  self.widgets.voteNum:setText(self:GetCountStr(MapRewardClass:GetMapTotlaScore()))
end

function MakeCommentNewView:GetCommentText()
  return string_trim(self.widgets.commentText:getText())
end

function MakeCommentNewView:ChoiceIsSelected()
  return self.widgets.choiceTglBtn:isSelected()
end

function MakeCommentNewView:GetCountStr(num)
  if num == nil then
    return
  end
  local num = tonumber(num)
  if 10000 <= num then
    num = string.format("%.1f", num / 10000) .. GetS(3841)
  end
  return num
end
