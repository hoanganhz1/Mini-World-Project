local TeamupMinView = Class("TeamupMinView", ClassList.UIBaseView)

function TeamupMinView:Create(param)
  return ClassList.TeamupMinView.new(param)
end

function TeamupMinView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(5000)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.memberIcon = {}
end

function TeamupMinView:InitView()
  self.title1 = self.root:getChild("Title1")
  self.title2 = self.root:getChild("Title2")
  self.readyFlag = self.root:getChild("Flag")
  self.messageIcon = self.root:getChild("MessageIcon")
  self.messageNumBkg = self.root:getChild("MessageNumBkg")
  self.messageNum = self.root:getChild("MessageNum")
  for i = 1, self.define.MemberIconNum do
    self.memberIcon[i] = self.root:getChild("Member" .. i)
  end
  self.moiveclip = self.widgets.btn_Min:getChild("movie")
  self.title1:setText(GetS(26059))
  self.title2:setText(GetS(9312304))
  self.moiveclip:setVisible(false)
  self.teamupService = GetInst("TeamupService")
  self.bkg = self.root:getChild("bkg")
  self:loadGuideWidgets()
  self.soundCtrl = self.root:getController("sound")
end

function TeamupMinView:UpdateMemberDisplay(memberMaxNum, statusList)
  for i = 1, self.define.MemberIconNum do
    if memberMaxNum < i then
      self.memberIcon[i]:setVisible(false)
    else
      local status = statusList[i] or self.define.MemberStatus.None
      self.memberIcon[i]:setURL(self.define.MemberStatusIcon[status])
      self.memberIcon[i]:setVisible(true)
    end
  end
  local bkgPos = self.bkg:getPosition()
  local centerpos = bkgPos.x + self.bkg:getWidth() / 2
  local posX = centerpos - memberMaxNum * self.define.MemberIconWidth / 2
  self.memberIcon[1]:setPosition(posX, 45)
end

function TeamupMinView:UpdateMessageNum(newMessageNum)
  if newMessageNum and 0 < newMessageNum then
    self.readyFlag:setVisible(false)
    self.messageIcon:setVisible(true)
    self.messageNumBkg:setVisible(true)
    self.messageNum:setVisible(true)
    self.messageNum:setText(newMessageNum)
  else
    self.readyFlag:setVisible(true)
    self.messageIcon:setVisible(false)
    self.messageNumBkg:setVisible(false)
    self.messageNum:setVisible(false)
  end
end

function TeamupMinView:ShowMovie()
  if not (self.teamupService and self.teamupService:GetMemberNum() > 1) or not self.teamupService:IsAllMemberReady() then
    self.title1:setText(GetS(26059))
    self.moiveclip:setVisible(false)
  else
    self.title1:setText(GetS(111385))
    self.moiveclip:setVisible(true)
  end
end

function TeamupMinView:loadGuideWidgets()
  local guideservice = GetInst("TeamupGuideService")
  if guideservice then
    local guideObjs = {}
    guideObjs[guideservice.def_Step.Step_Maximize] = self.widgets.guideStep7
    guideservice:RegGuideObjs(guideObjs)
  end
end

function TeamupMinView:SoundCtrl(state)
  if YouMeVoiceMgr and YouMeVoiceMgr:GetIsTeam() then
    if not tolua.isnull(self.soundCtrl) and state < self.soundCtrl:getPageCount() then
      self.soundCtrl:setSelectedIndex(state)
    end
  else
    self.soundCtrl:setSelectedIndex(0)
  end
end
