local TeamupMainView = Class("TeamupMainView", ClassList.UIBaseView)

function TeamupMainView:Create(param)
  return ClassList.TeamupMainView.new(param)
end

function TeamupMainView:Init(param)
  self.super:Init(param)
  self.root:SetFrameLevel(1502)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TeamupMainView:InitView()
  self.bkg = self.root:getChild("ld_bkg")
  self.teamName = self.root:getChild("lbl_teamname")
  self.teamcode_label = self.root:getChild("rlb_teamCode")
  self.statusBkg = self.root:getChild("bg_status")
  self.status = self.root:getChild("lbl_status")
  self.reportPanel = self.root:getChild("reportFrame")
  self.msgDisplayFrame = self.root:getChild("Messages")
  self.callParnerTime = self.widgets.btn_CallPartner:getChild("lbl_Time")
  self.btncall_controler = self.widgets.btn_CallPartner:getController(self.define.btn_call_controller)
  self.RewardTips = self.widgets.btn_reward:getChild("tips")
  self.bkg:setURL("ui/mobile/texture0/bigtex/img_team_main_back.png")
  self:HideChatBubble()
  self.widgets.guide5_effectlight = {}
  self.widgets.guide6_effectlight = {}
  for i = 1, self.define.effectlightcount do
    local guide5_effectlight = self.root:getChildByPath("GuideStep5.root.light" .. i)
    guide5_effectlight:setVisible(false)
    table.insert(self.widgets.guide5_effectlight, guide5_effectlight)
    local guide6_effectlight = self.root:getChildByPath("GuideStep6.root.light" .. i)
    guide6_effectlight:setVisible(false)
    table.insert(self.widgets.guide6_effectlight, guide6_effectlight)
  end
  self:loadGuideWidgets()
  self.ctrls = {}
  self.ctrls.userModelCtrs = {}
  for i = 1, self.define.playerMax do
    local userModel = self.root:getChild("usermode" .. i)
    local userModelCtr = userModel:getController("sound")
    table.insert(self.ctrls.userModelCtrs, userModelCtr)
  end
  self.ctrls.speekCtrl = self.root:getController("speekCtrl")
  self.ctrls.speekbtnCtrl = self.widgets.btn_SpeakerSwitch:getController("button")
  self.ctrls.miscbtnCtrl = self.widgets.btn_MicSwitch:getController("button")
  self.tipFrom = self.root:getChild("Tip")
  self.TipIcon = self.tipFrom:getChild("n0")
  self.TipTration = self.root:getTransition("Tip")
end

function TeamupMainView:HideModelTitleName(desIdx)
  for index = 1, self.define.playerMax do
    local condition = not desIdx or index == desIdx
    if condition then
      local name = self.root:getChildByPath("usermode" .. index .. ".rlb_name")
      local leaderPic = self.root:getChildByPath("usermode" .. index .. ".ld_flag")
      local gender = self.root:getChildByPath("usermode" .. index .. ".ld_gender")
      local base = self.root:getChildByPath("usermode" .. index .. ".bg_role_shadow")
      if self.ctrls.userModelCtrs[index] then
        self.ctrls.userModelCtrs[index]:setSelectedIndex(0)
      end
      gender:setVisible(false)
      name:setVisible(false)
      leaderPic:setVisible(false)
      base:setVisible(false)
      if desIdx then
        break
      end
    end
  end
end

function TeamupMainView:GetCustomKv(obj, k)
  if obj and k then
    local customData = obj:getCustomData()
    if "table" ~= type(customData) then
      customData = {}
    end
    return customData[k]
  end
  return nil
end

function TeamupMainView:SetCustomKv(obj, k, v)
  if obj and k then
    local customData = obj:getCustomData()
    if "table" ~= type(customData) then
      customData = {}
    end
    customData[k] = v
    obj:setCustomData(customData)
  end
end

function TeamupMainView:DetachActorBody(index)
  local modeview, modelViewUI = self:GetModelView(index)
  if modeview == nil then
    return
  end
  local actor = modeview:getActorBody()
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modeview:detachActorBody(actor)
    else
      actor:detachUIModelView(modeview)
    end
    actor = nil
  end
  self:SetCustomKv(modelViewUI, "token", nil)
end

function TeamupMainView:BindModelMember(members)
  for index, modelViewUI in ipairs(self.widgets.modelViewUIs) do
    if members[index] then
      self:SetCustomKv(modelViewUI, "uin", members[index].uin)
    else
      self:SetCustomKv(modelViewUI, "uin", nil)
      self:HideModelTitleName(index)
      self:DetachActorBody(index)
    end
  end
end

function TeamupMainView:CheckModelBindMember(index, uin)
  local modeview, modelViewUI = self:GetModelView(index)
  return self:GetCustomKv(modelViewUI, "uin") == uin
end

function TeamupMainView:CheckModelBindToken(index, token)
  local modeview, modelViewUI = self:GetModelView(index)
  return self:GetCustomKv(modelViewUI, "token") == token
end

function TeamupMainView:teamupSeatInfoSetCustomBody(actorboody, seatInfo, uin)
  if not seatInfo or seatInfo == {} or seatInfo == "" then
    return
  end
  uin = uin or AccountManager:getUin()
  local seatID = seatInfo.seatid
  threadpool:work(function()
    local code, texPath = GetInst("ShopService"):VerifyARTexture(uin, seatID, seatInfo)
    
    local function safeActorMethod(funcName, ...)
      if not tolua.isnull(actorboody) and actorboody[funcName] then
        actorboody[funcName](actorboody, ...)
        MiniLog("hrlaaa")
      else
        MiniLog("hrlbbb")
      end
    end
    
    safeActorMethod("addAnimModel", 2)
    if code == 1 or uin == AccountManager:getUin() and code ~= 2 and code ~= -1 then
      safeActorMethod("setARTexPaht", texPath)
      safeActorMethod("hideAvatarPartModel", 1)
      safeActorMethod("hideAvatarPartModel", 4)
      safeActorMethod("hideAvatarPartModel", 6)
      if seatInfo.texture.Style then
        local style = seatInfo.texture.Style
        local result = true
        if style.Solid and style.Solid == 1 then
          result = safeActorMethod("resetAcotorTexture", true)
        else
          result = safeActorMethod("resetAcotorTexture", false)
        end
        if style.Tinting and style.Tinting == 1 then
          result = safeActorMethod("alterAvatarPartColor", (style.Hue + 1) / 2, (style.Saturability + 1) / 2, (style.Brightness + 1) / 2, 0, 0, 1)
        else
          result = safeActorMethod("alterBodyStyle", style.Hue, style.Saturability, style.Brightness, style.Acutance, style.Solid == 1 or false)
        end
        if not result then
        end
      else
        result = safeActorMethod("resetAcotorTexture", false)
      end
      if string.find(texPath, "entity/player/player12") then
        safeActorMethod("setBodyType", 3)
        SetDefaultAvatarModel(actorboody)
      else
        safeActorMethod("setBodyType", 4)
      end
    else
      safeActorMethod("setBodyType", 3)
      SetDefaultAvatarModel(actorboody)
    end
    if seatInfo and seatInfo.skin then
      for k, v in pairs(seatInfo.skin) do
        if v and v.cfg then
          safeActorMethod("addAvatarPartModel", v.cfg.ModelID, v.cfg.Part)
          if v.cfg.ShieldID and 0 < #v.cfg.ShieldID then
            local shieldID = loadstring("return " .. v.cfg.ShieldID)()
            for i = 1, #shieldID do
              if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
                safeActorMethod("hideAvatarPartModel", shieldID[i])
              end
            end
          end
          if v.skin and v.skin.Data and v.skin.Data.DyeInfo and next(v.skin.Data.DyeInfo) then
            for p, q in pairs(v.skin.Data.DyeInfo) do
              local blockInfo = q
              if #q == 4 then
                safeActorMethod("alterAvatarPartColor", q[2], q[3], q[4], v.cfg.Part, v.cfg.ModelID, q[1])
              end
            end
          end
        end
      end
    end
  end)
  return
end

function TeamupMainView:ShowMode(playerDesc)
  local index = playerDesc.index
  local state = playerDesc.state
  local uin = playerDesc.uin
  local actorType = playerDesc.kind
  local skinID = 0
  if actorType == 2 and playerDesc.actor and playerDesc.actor.getSkinID then
    skinID = playerDesc.actor:getSkinID()
  end
  local modeview, modelViewUI = self:GetModelView(index)
  if modeview == nil then
    return
  end
  local leaderPic = self.root:getChildByPath("usermode" .. index .. ".ld_flag")
  leaderPic:setVisible(false)
  if state and index ~= 3 and state ~= 1 then
    leaderPic:setVisible(true)
    leaderPic:setURL("ui://Teamup/Image/icon_team_ready")
  end
  if playerDesc then
    local base = self.root:getChildByPath("usermode" .. index .. ".bg_role_shadow")
    base:setVisible(true)
    if index == 3 then
      leaderPic:setVisible(true)
      leaderPic:setURL("ui://Teamup/Image/icon_team_teamleader")
    end
    if self.ctrls.userModelCtrs[index] then
      self.ctrls.userModelCtrs[index]:setSelectedIndex(0)
    end
    local nameColor = {
      r = 61,
      g = 69,
      b = 70
    }
    if playerDesc.uin == AccountManager:getUin() then
      nameColor = {
        r = 254,
        g = 126,
        b = 0
      }
    end
    local name = self.root:getChildByPath("usermode" .. index .. ".rlb_name")
    name:setVisible(true)
    local strName = DefMgr:filterString(playerDesc.name)
    G_VipNamePreFixEntrency(name, playerDesc.uin, strName, nameColor)
    modeview:setCameraWidthFov(30)
    modeview:setCameraLookAt(0, 220, -1200, 0, 128, 0)
    modeview:setActorPosition(0, -170, 960)
    if not self:CheckModelBindToken(index, playerDesc.token) then
      self:DetachActorBody(index)
    end
    if playerDesc.actor then
      self:SetCustomKv(modelViewUI, "token", playerDesc.token)
      if 3 == actorType and playerDesc.seatInfo then
        self:teamupSeatInfoSetCustomBody(playerDesc.actor, playerDesc.seatInfo, uin)
      end
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modeview:attachActorBody(playerDesc.actor, 0, false)
      else
        playerDesc.actor:attachUIModelView(modeview, 0, false)
      end
      playerDesc.actor:setScale(1.8)
      modeview:setRotateAngle(360)
      local skinDef
      if actorType == 2 and 0 < skinID then
        skinDef = DefMgr:getRoleSkinDef(skinID)
        if skinDef and skinDef.WindowScale and 0 < skinDef.WindowScale then
          playerDesc.actor:setScale(skinDef.WindowScale)
        end
      end
      playerDesc.actor:playAnimBySeqId(100100)
      local adduin = GetInst("TeamupService"):GetAddTeamUin()
      if uin and adduin == uin and actorType ~= 1 then
        playerDesc.actor:playAnimBySeqId(100140)
      end
    end
  end
end

function TeamupMainView:GetModelView(index)
  local modeview = self.widgets.modelViewUIs[index]:getOrInitModelView()
  return modeview or nil, self.widgets.modelViewUIs[index]
end

function TeamupMainView:GetChatBubbleText(index)
  local text = self.root:getChildByPath("usermode" .. index .. ".chatBubble.lbl_text")
  return text or nil
end

function TeamupMainView:GetChatBubbleBkg(index)
  local bkg = self.root:getChildByPath("usermode" .. index .. ".chatBubble.ld_img")
  return bkg or nil
end

function TeamupMainView:VisibleMsgDisplayFrame(show)
  if tolua.isnull(self.msgDisplayFrame) then
    return
  end
  if show then
    self.msgDisplayFrame:setVisible(true)
  else
    self.msgDisplayFrame:setVisible(false)
  end
end

function TeamupMainView:Refresh()
  local data = GetInst("TeamupService"):GetTeamupData()
  if data then
    self:setTeamName(data.team_name)
    local myUin = AccountManager:getUin()
    if myUin == tonumber(data.leader_uin) and data.verified_team_name and data.verified_team_name ~= "" then
      self:setTeamName(data.verified_team_name)
    end
    self:setTeamCode(data)
    self:ShowTeamStatus(true, GetInst("TeamupService"):getIsPublicTeam())
  else
    self:ShowTeamStatus(false)
  end
  self:VisibleReportPanel(false)
end

function TeamupMainView:ShowCallParnerTime()
  if tolua.isnull(self.widgets.btn_CallPartner) then
    return
  end
  local curTime = self.define.callParnerTime
  local service = GetInst("TeamupService")
  local data = service:GetTeamupData()
  
  local function hasMemberUnReady()
    if data and data.members and #data.members > 0 then
      local myuin = AccountManager:getUin()
      for _, v in ipairs(data.members) do
        if v.uin ~= myuin and v.state == 1 then
          return true
        end
      end
    end
  end
  
  if service:IsLeader(AccountManager:getUin()) then
    self.widgets.btn_CallPartner:setVisible(true)
    if hasMemberUnReady() then
      self.widgets.btn_CallPartner:setTouchable(true)
      if self.btncall_controler then
        self.btncall_controler:setSelectedIndex(0)
      end
    else
      self.widgets.btn_CallPartner:setTouchable(false)
      if self.btncall_controler then
        self.btncall_controler:setSelectedIndex(1)
      end
    end
  else
    self.widgets.btn_CallPartner:setVisible(false)
  end
  if curTime == 0 or os.time() - curTime > 60 then
    self.callParnerTime:setVisible(false)
  else
    self.callParnerTime:setVisible(true)
    self.callParnerTime:setColor({
      r = 255,
      g = 202,
      b = 2
    })
    self.callParnerTime:setText(tostring(60 - (os.time() - curTime)) .. "s")
  end
end

function TeamupMainView:setTeamName(name)
  if not tolua.isnull(self.teamName) then
    if not name or name == "" then
      name = GetS(26016)
    end
    name = DefMgr:filterString(name)
    self.teamName:setText(name)
  end
end

function TeamupMainView:setFaceReward(show)
  if not tolua.isnull(self.widgets.btn_reward) then
    self.widgets.btn_reward:setVisible(false)
    if show and GetInst("TeamupTaskRewardService") then
      GetInst("TeamupTaskRewardService"):ReqTeamupTaskConfig(function(cfg)
        if cfg.control == 1 then
          self.widgets.btn_reward:setVisible(true)
          self:setFaceRewardBubble(true)
        end
      end)
    end
  end
end

function TeamupMainView:setFaceRewardBubble(show)
  if not tolua.isnull(self.RewardTips) then
    if show and GetInst("TeamupTaskRewardService") then
      GetInst("TeamupTaskRewardService"):ReqStatus(function(retdata)
        local ret = safe_string2table(retdata)
        if ret and ret.ret == 0 then
          for k, v in pairs(ret.msg.prize_status) do
            if v == 1 then
              self.RewardTips:setVisible(true)
              standReportEvent("1005", "TEAM_MATCH_TOP", "TeamActivity", "view", {standby1 = 1})
              return
            end
          end
          standReportEvent("1005", "TEAM_MATCH_TOP", "TeamActivity", "view", {standby1 = 2})
        end
      end)
    else
      self.RewardTips:setVisible(false)
    end
  end
end

function TeamupMainView:setTeamCode(data)
  if not tolua.isnull(self.teamcode_label) then
    self.teamcode_label:setVisible(false)
    self.teamcode_label:setText("")
    self:setFaceReward(false)
    if data and data.team_code and data.team_code ~= "" then
      self.teamcode_label:setVisible(true)
      local codeText = "#cffffff" .. GetS(111370) .. "#n#cffe060" .. data.team_code
      self.teamcode_label:setText(GenerateUBBStr(codeText))
      standReportEvent("1005", "TEAM_MATCH_TOP", "TeamCode", "view")
      self:setFaceReward(true)
    end
  end
end

function TeamupMainView:IsReportPanelVisible()
  return self.reportPanel:isVisible()
end

function TeamupMainView:VisibleReportPanel(visible)
  if visible then
    self.reportPanel:setVisible(true)
  else
    self.reportPanel:setVisible(false)
  end
end

function TeamupMainView:UpdateReportEntry(showEntry)
  showEntry = false
  if showEntry then
    self.widgets.btn_more:setVisible(true)
  else
    self.widgets.btn_more:setVisible(false)
    self.reportPanel:setVisible(false)
  end
end

function TeamupMainView:UpdateSettingEntry(showEntry)
  if showEntry then
    self.widgets.btn_setting:setVisible(true)
  else
    self.widgets.btn_setting:setVisible(false)
  end
end

function TeamupMainView:HideChatBubble()
  for i = 1, self.define.playerMax do
    local chatBubble = self.root:getChildByPath("usermode" .. i .. ".chatBubble")
    local chatBubbleText = self.root:getChildByPath("usermode" .. i .. ".chatBubble.lbl_text")
    if not tolua.isnull(chatBubble) and not tolua.isnull(chatBubbleText) then
      chatBubbleText:setText("")
      chatBubbleText:setColor({
        r = 61,
        g = 69,
        b = 70
      })
      self.define.ChatBubbleFrame[i] = chatBubble
      self.define.ChatBubbleFrame[i]:setVisible(false)
      self.define.AllChatBubbleShowTime[i] = 0
    end
  end
end

function TeamupMainView:ShowTeamStatus(show, isPublicTeam)
  if show then
    self.statusBkg:setVisible(true)
    self.status:setVisible(true)
    if isPublicTeam then
      self.status:setText(GetS(111383))
    else
      self.status:setText(GetS(111384))
    end
  else
    self.statusBkg:setVisible(false)
    self.status:setVisible(false)
  end
end

function TeamupMainView:loadGuideWidgets()
  local guideservice = GetInst("TeamupGuideService")
  if guideservice then
    local guideObjs = {}
    guideObjs[guideservice.def_Step.Step_Start] = self.widgets.btn_GuideStep1
    guideObjs[guideservice.def_Step.Step_CallMember] = self.widgets.btn_GuideStep5
    guideObjs[guideservice.def_Step.Step_Minimize] = self.widgets.btn_GuideStep6
    guideservice:RegGuideObjs(guideObjs)
  end
end

function TeamupMainView:ShowGuide_Effect(step, isshow)
  local guideservice = GetInst("TeamupGuideService")
  if guideservice then
    if step == guideservice.def_Step.Step_CallMember then
      for i = 1, self.define.effectlightcount do
        self.widgets.guide5_effectlight[i]:setVisible(isshow)
      end
    elseif step == guideservice.def_Step.Step_Minimize then
      for i = 1, self.define.effectlightcount do
        self.widgets.guide6_effectlight[i]:setVisible(isshow)
      end
    end
  end
end

function TeamupMainView:BaseCtrlSelect(Ctrl, state)
  if state < Ctrl:getPageCount() then
    Ctrl:setSelectedIndex(state)
  end
end

function TeamupMainView:setUserModelType(index, state)
  if self.ctrls.userModelCtrs[index] then
    self:BaseCtrlSelect(self.ctrls.userModelCtrs[index], state)
  end
end

function TeamupMainView:setSpeekType(state)
  if state == 2 then
    return
  end
  self:BaseCtrlSelect(self.ctrls.speekCtrl, state)
end

function TeamupMainView:setSpeekbtnType(state)
  local lstate = 0
  if state == self.define.open then
    lstate = 0
  else
    lstate = 1
  end
  self:BaseCtrlSelect(self.ctrls.speekbtnCtrl, lstate)
end

function TeamupMainView:setMiscbtnType(state)
  local lstate = 0
  if state == self.define.open then
    lstate = 0
  else
    lstate = 1
  end
  self:BaseCtrlSelect(self.ctrls.miscbtnCtrl, lstate)
end

function TeamupMainView:setTipIco(State, IcoType)
  local Icon = {
    {
      "ui://Teamup/Image/icon_team_voice_no",
      "ui://Teamup/Image/icon_team_voice"
    },
    {
      "ui://Teamup/Image/icon_team_horn_no",
      "ui://Teamup/Image/icon_team_horn"
    }
  }
  self.TipIcon:setURL(Icon[IcoType][State])
  self.tipFrom:setVisible(true)
  GetInst("MiniUIComponents"):run(self.TipTration, "Transition.play", function()
    self.tipFrom:setVisible(false)
  end)
end
