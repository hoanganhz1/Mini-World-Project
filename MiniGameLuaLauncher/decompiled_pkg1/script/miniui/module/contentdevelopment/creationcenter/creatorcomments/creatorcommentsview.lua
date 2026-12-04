local CreatorCommentsView = Class("CreatorCommentsView", ClassList.UIBaseView)

function CreatorCommentsView:Create(param)
  return ClassList.CreatorCommentsView.new(param)
end

function CreatorCommentsView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreatorCommentsView:InitView()
end

function CreatorCommentsView:RenderListItem(itemIdx, item, data)
  local headIcon = item:getChild("headIcon")
  local headBord = item:getChild("headBord")
  GetInst("CreationCenterInterface"):SetHeadIcon(headIcon, headBord, tonumber(data.uin))
  local userNameLble = item:getChild("userName")
  local mapNameLbl = item:getChild("mapName")
  local commentLbl = item:getChild("comment")
  local timeLbl = item:getChild("timelbl")
  userNameLble:setText(data.name)
  local textStr = GetInst("CreationCenterInterface"):FormatLenStr(data.text, 50)
  commentLbl:setText(textStr)
  local dataStr = GetInst("CreationCenterInterface"):FormatTimeStr2(data.time)
  timeLbl:setText(dataStr)
  mapNameLbl:setText("\227\128\138" .. data.map .. "\227\128\139")
end
