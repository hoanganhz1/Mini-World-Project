local NewbieSkinTryPlayCtrl = Class("NewbieSkinTryPlayCtrl", ClassList.UIBaseCtrl)

function NewbieSkinTryPlayCtrl:Create(params)
  return ClassList.NewbieSkinTryPlayCtrl.new(params)
end

function NewbieSkinTryPlayCtrl:Init(params)
  self.super:Init(params)
  print("=======NewbieSkinTryPlayCtrl:Init()=======")
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      -320
    },
    actorScale = 1.5
  }
  self.define.roleLightBg = {
    "img_guide_light_blue",
    "img_guide_light_green",
    "img_guide_light_pink"
  }
  self.define.typeDescs = {
    GetS(100710),
    GetS(422),
    GetS(419),
    GetS(100711),
    GetS(100712),
    GetS(421),
    GetS(100713),
    GetS(420),
    GetS(423),
    GetS(100714)
  }
  self.define.styleImages = {
    "ui/mobile/texture0/bigtex/img_antiquity.png",
    "ui/mobile/texture0/bigtex/img_magic.png",
    "ui/mobile/texture0/bigtex/img_Lovely.png",
    "ui/mobile/texture0/bigtex/img_science.png"
  }
  self.define.sexImages = {
    "ui/mobile/texture0/bigtex/img_antiquity_boy.png",
    "ui/mobile/texture0/bigtex/img_antiquity_girl.png"
  }
  self.define.maxSkinCfgNum = 3
  self.define.typeResearchRow = 3
  self.define.typeResearchCol = 4
  self.define.researchTypeID = 1
  self.define.researchStyleID = 2
  self.define.researchSexID = 3
  self.define.researchSexSelectID = 10
  self.data = {}
  self.data.closeCallbackFunc = nil
  self.data.curResearchIndex = 0
  self.data.curIsUseRequesting = false
end

function NewbieSkinTryPlayCtrl:Start()
end

function NewbieSkinTryPlayCtrl:SetCloseCallbackFunc(func)
  self.data.closeCallbackFunc = func
end

function NewbieSkinTryPlayCtrl:Refresh()
  self.view:Refresh()
  self.view:ShowSelectView()
  local isNewPlayer = self.model:IsNewPlayerType()
  self.view:RefreshSelectView(self.model:GetSkinCfgs(), isNewPlayer)
  self.view:SetTitleText(GetS(100705))
  self:ReportSkinPlayStandData("NEWPLAYER_TRYON_CHOOSE", "Skin", "view")
  self:ReportSkinPlayStandData("NEWPLAYER_TRYON_CHOOSE", "Choose", "view")
end

function NewbieSkinTryPlayCtrl:Reset()
  self.super:Reset()
end

function NewbieSkinTryPlayCtrl:StartGotPlaySkin(selectSkin, isWait)
  local isSelectSuccess = false
  selectSkin = selectSkin or {}
  local code, ret = self:RequestGotPlaySkin(selectSkin)
  local retC = safe_string2table(ret)
  if code and code == ErrorCode.OK and retC and type(retC) == "table" then
    if retC.ret and retC.ret == ErrorCode.OK then
      isSelectSuccess = true
      AccountManager:notify_data_update()
      if isWait then
        threadpool:wait(1)
      end
    elseif retC.msg then
      ShowGameTips(retC.msg)
    end
  else
    self:HideView()
    GetInst("UIManager"):GetCtrl("NewbieCreateRole"):LoadSelectPlayerTypeView()
    GetInst("UIManager"):GetCtrl("NewbieCreateRole"):ShowSelectPlayerTypeView(self.data.closeCallbackFunc)
    return false
  end
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
    self.view:ShowCloseBt()
  end
  return isSelectSuccess
end

function NewbieSkinTryPlayCtrl:RequestGotPlaySkin(selectSkin)
  selectSkin = selectSkin or {}
  local httpUrl = g_http_root
  if 0 == get_game_env() then
    httpUrl = ClientUrl:GetUrlString("HttpMiniSheQu", "")
  end
  local url = httpUrl .. "miniw/business?"
  local reqParams = {
    act = "novice_guide_getskin",
    itemid = tostring(selectSkin.itemid or 0),
    skinid = tostring(selectSkin.skinid or 0),
    itemnum = tostring(selectSkin.num or 0)
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = 3
  local seq = gen_gid()
  ns_http.func.rpc_string_business(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil)
  return threadpool:wait(seq, timeout)
end

function NewbieSkinTryPlayCtrl:UsePlayerSkin_OnClick()
  if self.data.curIsUseRequesting then
    return
  end
  self.data.curIsUseRequesting = true
  local selId = this:GetParentFrame():GetClientID()
  ShowLoadLoopFrame2(true, "NewbieSkinTryPlayCtrl:UsePlayerSkin_OnClick")
  local selectSkin = self.model:GetSelectSkinCfg()
  local isGotSuccess = true
  if self.model:IsNewPlayerType() then
    selectSkin = self.model:GetSkinCfg(selId)
    self.model:SetSelectSkinCfg(selectSkin)
    selectSkin = self.model:GetSelectSkinCfg()
    isGotSuccess = self:StartGotPlaySkin(selectSkin, true)
  end
  if isGotSuccess then
    self:RequestUse(selectSkin)
    self.view:SetAllSelectBtGrey()
    if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
      self:HideView()
      GetInst("UIManager"):GetCtrl("NewbieCreateRole"):LoadSelectPlayerTypeView()
      GetInst("UIManager"):GetCtrl("NewbieCreateRole"):ShowSelectPlayerTypeView(self.data.closeCallbackFunc)
    end
  else
    self.data.curIsUseRequesting = false
  end
  ShowLoadLoopFrame2(false)
end

function NewbieSkinTryPlayCtrl:RequestUse(selectSkin)
  local isUseSuccess = false
  selectSkin = selectSkin or {}
  print("selectSkin", selectSkin)
  local skinId = selectSkin.skinid or 0
  print("useRoleSkinModel skinId", skinId)
  if 0 < skinId then
    local code, list, cfg = AccountManager:getAccountData():notifyServerUseAccountItem(selectSkin.itemid or 0, selectSkin.num)
    print("notifyServerUseAccountItem code", code)
    print("notifyServerUseAccountItem list", list)
    print("notifyServerUseAccountItem cfg", cfg)
    if code == ErrorCode.OK then
      if AccountManager:useRoleSkinModel(skinId) then
        GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
        ShowGameTips(GetS(615, selectSkin.itemName or ""), 3)
        isUseSuccess = true
      else
        ShowGameTips(GetS(3865), 3)
      end
    else
      ShowGameTips(GetS(100730), 3)
    end
  else
    ShowGameTips(GetS(3865), 3)
  end
  return isUseSuccess
end

function NewbieSkinTryPlayCtrl:UsePlayerSkin_OnMouseDown()
  local modelView = self.view:GetModelView(this:GetParentFrame())
  if modelView then
    self.model:SetModleViewAngle(modelView:getRotateAngle())
    local reportTable = {
      standby1 = tostring(self.model:GetSelectSkinCfg().skinid or 0)
    }
    self:ReportSkinPlayStandData("NEWPLAYER_TRYON_CHOOSE", "Skin", "click", reportTable)
  end
end

function NewbieSkinTryPlayCtrl:UsePlayerSkin_OnMouseMove()
  local modelView = self.view:GetModelView(this:GetParentFrame())
  if not modelView then
    return
  end
  local posX = modelView:getActorPosX()
  local posY = modelView:getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.model:GetModleViewAngle()
    modelView:setRotateAngle(angle)
  end
end

function NewbieSkinTryPlayCtrl:SelectPlayerSkin_OnClick()
  local selId = this:GetParentFrame():GetClientID()
  local curUseSkin = self.model:GetSkinCfg(selId)
  ShowLoadLoopFrame2(true, "NewbieSkinTryPlayCtrl:SelectPlayerSkin_OnClick")
  local isGotSuccess = self:StartGotPlaySkin(curUseSkin, false)
  if isGotSuccess then
    self.model:SetSelectSkinCfg(curUseSkin)
    local reportTable = {
      standby1 = tostring(self.model:GetSelectSkinCfg().skinid or 0)
    }
    self:ReportSkinPlayStandData("NEWPLAYER_TRYON_CHOOSE", "Choose", "click", reportTable)
  end
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
    self:ShowResearchPageIndex(self.define.researchTypeID)
  end
  ShowLoadLoopFrame2(false)
end

function NewbieSkinTryPlayCtrl:SelectResearchType_OnClick()
  local index = this:GetClientID()
  print("SelectResearchType_OnClick index", index)
  local bPress = self.view:ClickResearchBt(index)
  print("SelectResearchType_OnClick bPress", bPress)
  self.model:SetSelectTypeCfg(index, bPress)
  self:RefreshResearchNextBt()
end

function NewbieSkinTryPlayCtrl:SelectResearchNext_OnClick()
  local selId = this:GetClientID()
  print("SelectResearchNext_OnClick selId", selId)
  self:ShowResearchPageIndex(selId + 1)
end

function NewbieSkinTryPlayCtrl:SelectResearchStyle_OnClick()
  local selId = this:GetClientID()
  print("SelectResearchStyle_OnClick selId", selId)
  if selId > self.define.researchSexSelectID then
    selId = selId - self.define.researchSexSelectID
    self.view:RefreshSexBtSelectView(selId, #self.define.sexImages)
    if self.define.sexImages[selId] then
      self.model:SetSexIndex(selId)
    end
  else
    self.view:RefreshStyleBtSelectView(selId, #self.define.styleImages)
    if self.define.styleImages[selId] then
      self.model:SetStyleIndex(selId)
    end
  end
  self:RefreshResearchNextBt()
end

function NewbieSkinTryPlayCtrl:ShowResearchPageIndex(index)
  index = index or 1
  if index >= self.define.researchTypeID and index <= self.define.researchSexID and self.data.curResearchIndex < self.define.researchSexID then
    self.data.curResearchIndex = index
    self:RefreshResearchNextBt()
    self:RefreshResearchTitle()
    self:RefreshResearchPageDesc()
    if self.define.researchTypeID == index then
      self.view:ShowResearchView()
      self.view:ShowResearchTypeView()
      self.view:CloseResearchStyleView()
      self.view:CloseResearchSexSelectView()
      self.view:RefreshResearchType(self.define.typeDescs)
      self.view:HideBackBtView()
    elseif self.define.researchStyleID == index then
      self.view:CloseResearchTypeView()
      self.view:CloseResearchSexSelectView()
      self.view:ShowResearchStyleView()
      self.view:RefreshResearchStyleView(self.define.styleImages)
      self.view:ShowBackBtView()
    elseif self.define.researchSexID == index then
      self.view:CloseResearchTypeView()
      self.view:CloseResearchStyleView()
      self.view:ShowResearchSexSelectView()
      self.view:RefreshResearchSexSelectView(self.define.sexImages)
      self.view:ShowBackBtView()
    end
  else
    self.view:CloseResearchView()
    if next(self.model:GetSelectSkinCfg()) ~= nil then
      self.view:CloseSelectView()
      self.view:ShowUseRoleView()
      local skinCfgs = self.model:GetSkinCfgs()
      local curUseSkin = self.model:GetSelectSkinCfg()
      local selIndex = self.model:GetSkinCfgIndex(curUseSkin)
      self.view:RefreshUseView(curUseSkin, selIndex)
      self.view:SetTitleText(GetS(100709))
    else
    end
  end
end

function NewbieSkinTryPlayCtrl:SelectResearchBack_OnClick()
  self:ReportSkinPlayStandData("NEWPLAYER_TRYON_POPUP", "Close", "view")
  self:ReportSkinPlayStandData("NEWPLAYER_TRYON_POPUP", "OK", "view")
  self:ReportSkinPlayStandData("NEWPLAYER_TRYON_POPUP", "Quite", "view")
  MessageBox(54, GetS(100717), function(btn)
    if btn == "left" then
      self:CloseFuncCallback(true)
      self.view:CloseResearchView()
      self:ReportSkinPlayStandData("NEWPLAYER_TRYON_POPUP", "Quite", "click")
      self:HideView()
    elseif btn == "right" then
      self:ReportSkinPlayStandData("NEWPLAYER_TRYON_POPUP", "OK", "click")
    end
  end, nil, nil, nil, true, function()
    self:ReportSkinPlayStandData("NEWPLAYER_TRYON_POPUP", "Close", "click")
  end)
end

function NewbieSkinTryPlayCtrl:RefreshResearchNextBt()
  local btDesc = GetS(3772)
  local enable = false
  local grey = true
  if self.data.curResearchIndex == self.define.researchSexID then
    btDesc = GetS(3777)
    local selectSex = self.model:GetSexIndex()
    enable = 0 < selectSex
    grey = selectSex <= 0
  elseif self.data.curResearchIndex == self.define.researchTypeID then
    local selectTypeCfgs = self.model:GetSelectTypeCfgs()
    local selectTypeCfgNum = #selectTypeCfgs
    enable = 0 < selectTypeCfgNum
    grey = selectTypeCfgNum <= 0
  elseif self.data.curResearchIndex == self.define.researchStyleID then
    local selectStyle = self.model:GetStyleIndex()
    enable = 0 < selectStyle
    grey = selectStyle <= 0
  end
  self.view:SetResearchNCBtEnable(enable, grey)
  self.view:SetResearchNextBtText(btDesc, self.data.curResearchIndex)
end

function NewbieSkinTryPlayCtrl:RefreshResearchTitle()
  local titleDesc = GetS(100708)
  if self.data.curResearchIndex == self.define.researchTypeID then
    titleDesc = GetS(100706)
  end
  self.view:SetResearchTitleText(titleDesc)
end

function NewbieSkinTryPlayCtrl:RefreshResearchPageDesc()
  self.view:SetResearchPageText(tostring(self.data.curResearchIndex) .. "/" .. tostring(self.define.researchSexID))
end

function NewbieSkinTryPlayCtrl:CloseSelectRoleView_OnClick()
  self:CloseFuncCallback(false)
  self:HideView()
end

function NewbieSkinTryPlayCtrl:HideView()
  GetInst("UIManager"):Close("NewbieSkinTryPlay")
  GetInst("UIManager"):resetPathLoadState("NewbieSkinTryPlay")
  GetInst("UIManager"):DelCtrl("NewbieSkinTryPlay")
end

function NewbieSkinTryPlayCtrl:CloseFuncCallback(giveup)
  if self.data.closeCallbackFunc and type(self.data.closeCallbackFunc) == "function" then
    self.data.closeCallbackFunc(giveup)
  end
end

function NewbieSkinTryPlayCtrl:ReportSkinPlayStandData(cId, oID, evCode, evTable)
  standReportEvent("3701", cId, oID, evCode, evTable)
end
