local OnlineFriendView = Class("OnlineFriendView", ClassList.UIBaseView)

function OnlineFriendView:Create(param)
  return ClassList.OnlineFriendView.new(param)
end

function OnlineFriendView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function OnlineFriendView:InitView()
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if 0 < screenEdgeOffset then
    self.widgets.edgeObj:setWidth(screenEdgeOffset)
  end
end

function OnlineFriendView:SetAchieve(wholeInfoCompAchievementIcon, achieveData)
  wholeInfoCompAchievementIcon:setVisible(false)
  if "table" == type(achieveData) and achieveData.id and achieveData.level then
    UIAchievementMgr.t_data:InitAchieveResources()
    local icon_Res = UIAchievementMgr:GetIconResources(achieveData.id)
    local frame_Res = UIAchievementMgr:GetFrameResources(achieveData.level)
    local achieveIcon = wholeInfoCompAchievementIcon:getChild("iconLoader")
    local achieveFrame = wholeInfoCompAchievementIcon:getChild("frameLoader")
    achieveIcon:setIcon("")
    achieveFrame:setIcon("")
    if icon_Res then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceAchievement"
      })
      achieveIcon:setIcon("ui://IconSourceAchievement/" + icon_Res.icon_name)
      wholeInfoCompAchievementIcon:setVisible(true)
    end
    if frame_Res then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceAchievement"
      })
      achieveFrame:setIcon("ui://IconSourceAchievement/" + frame_Res)
      wholeInfoCompAchievementIcon:setVisible(true)
    end
  end
end

function OnlineFriendView:SetExpert(wholeInfoCompExpertIconLoader, expert)
  wholeInfoCompExpertIconLoader:setVisible(false)
  if "table" == type(expert) then
    local stat = expert.stat or 0
    local level = expert.level or 0
    if stat == 2 then
      local index = level + 1
      local uvName = "cwjsj_huizhang0" .. index
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceExpert"
      })
      wholeInfoCompExpertIconLoader:setIcon("ui://IconSourceExpert/" + uvName)
      wholeInfoCompExpertIconLoader:setVisible(true)
    end
  end
end

function OnlineFriendView:SetBattlePass(wholeInfoCompBattlePassIconLoader, level)
  wholeInfoCompBattlePassIconLoader:setVisible(false)
  wholeInfoCompBattlePassIconLoader:setTouchable(false)
  if "number" == type(level) and 0 < level then
    local levelCfg = GetInst("NewBattlePassConfig"):GetLevelCfgByLevel(level)
    if levelCfg then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/BattlePass"
      })
      local name = levelCfg.Icon or "level_1"
      wholeInfoCompBattlePassIconLoader:setURL(string.format("ui://BattlePass/%s", name .. "s"))
      wholeInfoCompBattlePassIconLoader:setVisible(true)
      wholeInfoCompBattlePassIconLoader:setTouchable(true)
    end
  end
end

function OnlineFriendView:setBestPartnerInfo(bestPartner, BestPartner)
  if BestPartner then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/BestPartner"
    })
    bestPartner:setVisible(true)
    local bestPartnerIcon = bestPartner:getChild("Icon")
    local bestPartnerValue = bestPartner:getChild("value")
    bestPartnerIcon:setURL(BestPartner.newIconPath)
    bestPartnerValue:setText(tostring(BestPartner.tacitnum))
  else
    bestPartner:setVisible(false)
  end
end

function OnlineFriendView:CheckState_FuncBtn_FriendTrack(trackBtnObj, uin)
  local trackState, confirmStep, ingameExdata = FriendTraceMgr:GetFridTrackState(uin)
  local ctrl = trackBtnObj:getController("opTrackCtrl")
  local curPage = ctrl:getSelectedPage()
  local bolTrace = false
  local btnTraceState
  local contentTxt = ""
  local contentTip = ""
  self:SetFuncBtnVisible(trackBtnObj, true)
  if trackState == FriendTraceMgr.define.trackType.Direct then
    ctrl:setSelectedPage("track")
    self:SetFuncBtnTouchable(trackBtnObj, true)
    btnTraceState, contentTxt, contentTip = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
    if btnTraceState == FriendMgr.define.defineBtnTraceStateType.normal then
      self:SetFuncBtnGreyed(trackBtnObj, false)
      bolTrace = true
    else
      self:SetFuncBtnGreyed(trackBtnObj, true)
    end
  elseif trackState == FriendTraceMgr.define.trackType.Confirm then
    self:SetFuncBtnTouchable(trackBtnObj, true)
    btnTraceState, contentTxt, contentTip = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
    if btnTraceState == FriendMgr.define.defineBtnTraceStateType.normal then
      self:SetFuncBtnGreyed(trackBtnObj, false)
      bolTrace = true
    else
      self:SetFuncBtnGreyed(trackBtnObj, true)
    end
    if confirmStep == FriendTraceMgr.define.traceConfirmStep.Allow then
      ctrl:setSelectedPage("track")
    elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Reject then
      ctrl:setSelectedPage("rejected")
      self:SetFuncBtnGreyed(trackBtnObj, true)
      contentTip = GetS(4984)
    elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Req then
      ctrl:setSelectedPage("progressing")
      self:SetFuncBtnTouchable(trackBtnObj, false)
      self:SetFuncBtnGreyed(trackBtnObj, true)
      contentTip = GetS(9312014)
    else
      ctrl:setSelectedPage("apply")
    end
  else
    ctrl:setSelectedPage("track")
    self:SetFuncBtnGreyed(trackBtnObj, true)
    contentTxt = GetS(28811)
    contentTip = GetS(28811)
    self:SetFuncBtnVisible(trackBtnObj, false)
    local maxPlayerNum = ingameExdata.maxPlayerNum or 1
    if ingameExdata and ingameExdata.canFriendTrace == false and 1 < maxPlayerNum then
      contentTxt = GetS(1112940)
      contentTip = GetS(28811)
    end
    if ingameExdata and ingameExdata.teamMode then
      contentTip = GetS(111366)
    end
  end
  return ctrl:getSelectedPage(), bolTrace, contentTxt, contentTip
end

function OnlineFriendView:SetFuncBtnTouchable(btnObj, value)
  btnObj:setTouchable(value and true or false)
end

function OnlineFriendView:SetFuncBtnGreyed(btnObj, value)
  local children = btnObj:getChildren()
  for index, child in ipairs(children) do
    if child.setGrayed then
      if value then
        child:setGrayed(true)
      else
        child:setGrayed(false)
      end
    end
  end
end

function OnlineFriendView:SetFuncBtnVisible(btnObj, value)
  btnObj:setVisible(value)
end

function OnlineFriendView:AddHeadToPool(obj)
  if self.__AddHeadToPoolOnceError or not gFunc_isFileExist("ui/snap_empty.png") then
    return
  end
  
  local function exeFunc()
    if tolua.type(obj) == "miniui.GLoader" then
      if not (obj:getURL() == "" and obj:IsContentLoaded()) or not obj:getContent() then
        return
      end
      if self.widgets.headPool:numChildren() >= 20 then
        self.widgets.headPool:removeChildAt(self.widgets.headPool:numChildren() - 1)
      end
      local objContent = obj:getContent()
      objContent = tolua.cast(objContent, "cc.Sprite")
      if not objContent.getSpriteFrame or not objContent.setSpriteFrame then
        return
      end
      local bindUin = tonumber(obj:getCustomData()) or 0
      local poolObj = self.widgets.headPool:getChild(tostring(bindUin))
      if bindUin <= 0 or poolObj then
        return
      end
      poolObj = GLoader:create()
      poolObj:setVisible(false)
      tolua.cast(poolObj:getContent(), "cc.Sprite"):setSpriteFrame(objContent:getSpriteFrame())
      poolObj:setName(tostring(bindUin))
      self.widgets.headPool:addChildAt(poolObj, 0)
    end
  end
  
  local isOk = SafeCallFunc(exeFunc)
  if not isOk then
    self.__AddHeadToPoolOnceError = true
  end
end

function OnlineFriendView:SetHeadFromPool(obj, bindUin)
  if self.__SetHeadFromPoolOnceError then
    return false
  end
  
  local function exeFunc()
    if tolua.type(obj) == "miniui.GLoader" and obj:getContent() then
      local poolObj = self.widgets.headPool:getChild(tostring(bindUin))
      if not poolObj then
        return
      end
      self.widgets.headPool:setChildIndex(poolObj, 0)
      local align = obj:getAlign()
      if not gFunc_isFileExist("ui/snap_empty.png") then
        return false
      end
      obj:setURL("ui/snap_empty.png")
      tolua.cast(obj:getContent(), "cc.Sprite"):setSpriteFrame(tolua.cast(poolObj:getContent(), "cc.Sprite"):getSpriteFrame())
      obj:setAlign(align ~= 0 and 0 or 1)
      obj:setAlign(align)
      return true
    end
    return false
  end
  
  local isOk, ret = SafeCallFunc(exeFunc)
  if not isOk then
    self.__SetHeadFromPoolOnceError = true
    return false
  end
  return ret
end
