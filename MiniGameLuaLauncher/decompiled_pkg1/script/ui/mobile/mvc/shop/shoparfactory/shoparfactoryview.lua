local ShopARFactoryView = Class("ShopARFactoryView", ClassList.UIBaseView)

function ShopARFactoryView:Create(param)
  return ClassList.ShopARFactoryView.new(param)
end

function ShopARFactoryView:Init()
  self.bgView = self:GetChild("BgView")
  self.actorBgView = self:GetChild("ActorBgView")
  self.selectBgView = self:GetChild("SelectBgView")
  self.pageSlider = self:GetChild("Slider")
  self.title = self:GetChild("Title")
  self.FuncBtn = self:GetChild("FuncBtn")
  self.settingMenu = self:GetChild("SettingMenu")
  self.settingPanel = self:GetChild("SettingPanel")
  self.helpPanel = self:GetChild("HelpPanel")
  self.closeBtn = self:GetChild("CloseBtn")
  self.useActionBtn = self:GetChild("UseActionBtn")
  self.dress_guide_panel = getglobal("ShopARDressGuide")
  self.dance_guide_panel = getglobal("ShopARDanceGuide")
  self.danceStartBtn = getglobal("ShopARDressGuideBottomStartButton")
  self.danceDiyBtn = getglobal("ShopARDressGuideBottomDIYButton")
  self.dancePcStartBtn = getglobal("ShopARDressGuideBottomPCStartButton")
  self.danceCourseBtn = getglobal("ShopARDressGuideBottomCourseBtn")
  self.dancePcStartRedTag = getglobal("ShopARDressGuideBottomPCStartButtonRedTag")
  self.dancePcTips = getglobal("ShopARDressGuideBottomPCTips")
  self.dancePcMiniPBtn = getglobal("ShopARDressGuideBottomMiniPBtn")
  self.createTempleteBtn = getglobal("ShopARDressGuideBottomCreateTempleteButton")
  self.danceImg1 = getglobal("ShopARDanceGuideImg")
  self.danceImg2 = getglobal("ShopARDanceGuideImg2")
  self.danceDotSelect = getglobal("ShopARDanceGuideDotSelect")
  self.danceTypeTxt = getglobal("ShopARDanceGuideTypeTxt")
  self.danceImgDesc2 = getglobal("ShopARDanceGuideImgDesc2")
  self.helpFrame = getglobal("ShopARHelpFrame")
  self.helpFrameTitle = getglobal("ShopARHelpFrameTitleDesc")
  self.helpFrameContent = getglobal("ShopARHelpFrameBoxContent")
  self.DynamicBgView = self:GetChild("DynamicBgView")
  self.DynamicBgView:addBackgroundEffect(self.define.dynamicBgEffect.path, self.define.dynamicBgEffect.posX, self.define.dynamicBgEffect.posY, self.define.dynamicBgEffect.posZ)
  getglobal("ShopARDressGuideTitle"):SetText("\227\128\144" .. GetS(20347) .. "\227\128\145")
  self:SetPartText()
  self.define.importMiniPAvatarMaxNum = 20
  self.importMiniPAvatar = getglobal("ShopARImportMiniPAvatar")
  self.importMiniPAvatarContent = self:GetChild("Content", self.importMiniPAvatar)
  self.importMiniPAvatarEmpty = self:GetChild("Empty", self.importMiniPAvatar)
  self.importMiniPAvatarSlideP = self:GetChild("Plane", self.importMiniPAvatarContent)
  self.ShadowMaskView = getglobal("ShadowMaskFrame")
end

function ShopARFactoryView:CreatePageList()
  self.pages = {}
  for i = 1, #self.define.pageList do
    local aPage = self.define.pageList[i]
    local typeName = "Frame"
    local widgetName = self.pageSlider:GetName() .. "Item" .. i
    local templateName = "ShopARFactoryActorBgTemplate"
    local parentName = self.pageSlider:GetName()
    local widget = self:GetChild("Item" .. i, self.pageSlider)
    if not widget then
      widget = UIFrameMgr:CreateFrameByTemplate(typeName, widgetName, templateName, parentName)
      widget:SetClientID(i)
      self:GetChild("TitleNameL", widget):SetText(aPage.name)
      self:GetChild("TitleNameS", widget):SetText(aPage.name)
      if aPage.skinId then
        if aPage.isAvator then
          local actor = UIActorBodyManager:getAvatarBody(aPage.skinId, false)
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self:GetChild("ActorView", widget):attachActorBody(actor, 0, false)
          else
            actor:attachUIModelView(self:GetChild("ActorView", widget), 0, false)
          end
          actor:addAnimModel(2)
          actor:setBodyType(3)
          actor:setARTexPaht(aPage.avatorTexPath)
          actor:resetAcotorTexture()
        else
          local actor = UIActorBodyManager:getSkinBodyWithoutCache(aPage.skinId)
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self:GetChild("ActorView", widget):attachActorBody(actor, 0, false)
          else
            actor:attachUIModelView(self:GetChild("ActorView", widget), 0, false)
          end
        end
      end
    end
    table.insert(self.pages, widget)
  end
end

function ShopARFactoryView:UpdatePageItemAnim(index, animId)
  local item = self:GetChild("Item" .. index, self.pageSlider)
  local modelview = self:GetChild("ActorView", item)
  local actorbody = modelview:getActorBody()
  actorbody = tolua.cast(actorbody, "ActorBody")
  if actorbody then
    local cfgPage = self.define.pageList[index]
    if cfgPage.isAvator then
      if tonumber(animId) ~= cfgPage.animId then
        actorbody:playAnimByMotionId(tonumber(animId), true)
      else
        actorbody:playAnimBySeqId(cfgPage.animId)
      end
    else
      actorbody:playAnimByMotionId(tonumber(animId), true)
    end
  end
end

function ShopARFactoryView:UpdatePagePos(selectIndexs)
  for i = 1, #self.pages do
    local aPage = self.pages[i]
    local cfgPage = self.define.pageList[i]
    local animList = self.define.tempAnimList
    aPage:Hide()
    local modelview = self:GetChild("ActorView", aPage)
    local actor
    local scale = 0.9
    local actorPos = {
      0,
      0,
      100
    }
    self:GetChild("ActorView", aPage):deleteBackgroundEffect(self.define.lockEffect.path)
    self:GetChild("Lock", aPage):Hide()
    modelview:detachActorBody()
    if cfgPage.skinId then
      if cfgPage.isAvator then
        actor = UIActorBodyManager:getAvatarBody(cfgPage.skinId, false)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          modelview:attachActorBody(actor, 0, false)
        else
          actor:attachUIModelView(modelview, 0, false)
        end
        actor:addAnimModel(2)
        actor:setBodyType(3)
        actor:setARTexPaht(cfgPage.avatorTexPath)
        actor:resetAcotorTexture()
      else
        actor = UIActorBodyManager:getSkinBodyWithoutCache(cfgPage.skinId)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          modelview:attachActorBody(actor, 0, false)
        else
          actor:attachUIModelView(modelview, 0, false)
        end
      end
    end
    if i == selectIndexs[2] then
      self:GetChild("TitleBgL", aPage):Show()
      self:GetChild("TitleNameL", aPage):Show()
      self:GetChild("TitleBgS", aPage):Hide()
      self:GetChild("TitleNameS", aPage):Hide()
      scale = 1
      actorPos = {
        -20,
        0,
        100
      }
      local line = self:GetChild("TitleLine", aPage)
      line:SetSize(5, 71)
      line:SetPoint("bottomleft", self:GetChild("TitleBgL", aPage):GetName(), "topleft", 17, -2)
      if not self.define.pageList[i].isOpen then
        line:SetTexUV("img_line_enterar_font_g")
        self:GetChild("ActorView", aPage):addBackgroundEffect(self.define.lockEffect.path, self.define.lockEffect.posX, self.define.lockEffect.posY, self.define.lockEffect.posZ)
      else
        line:SetTexUV("img_line_enterar_font")
        if cfgPage.isAvator then
          if animList[i] ~= cfgPage.animId then
            actor:playAnimByMotionId(animList[i], true)
          else
            actor:playAnimBySeqId(cfgPage.animId)
          end
        else
          actor:playAnimByMotionId(animList[i], true)
        end
      end
    else
      self:GetChild("TitleBgL", aPage):Hide()
      self:GetChild("TitleNameL", aPage):Hide()
      self:GetChild("TitleBgS", aPage):Show()
      self:GetChild("TitleNameS", aPage):Show()
      scale = 0.6
      actorPos = {
        0,
        40,
        100
      }
      local line = self:GetChild("TitleLine", aPage)
      line:SetPoint("bottomleft", self:GetChild("TitleBgS", aPage):GetName(), "topleft", 17, -2)
      line:SetSize(5, 61)
      if not self.define.pageList[i].isOpen then
        line:SetTexUV("img_line_enterar_font_g")
        self:GetChild("Lock", aPage):Show()
      else
        line:SetTexUV("img_line_enterar_font")
        if actor then
          actor:stopAnimBySeqId(animList[i])
        end
      end
    end
    if actor then
      actor:setScale(scale)
      self:GetChild("ActorView", aPage):setActorPosition(actorPos[1], actorPos[2], actorPos[3])
      actor:showSkin("part1", false)
      actor:setNeedUpdateSkin(true)
    end
  end
  for i = 1, #selectIndexs do
    local aIndex = selectIndexs[i]
    local aPage = self.pages[aIndex]
    if aPage then
      aPage:SetPoint("left", self.pageSlider:GetName() .. "Plane", "left", (i - 1) * 390, 0)
      aPage:Show()
      local texturePath = self.define.pageList[aIndex].fontPath
      if get_game_env() >= 10 then
        texturePath = texturePath .. "_en"
      end
      texturePath = texturePath .. ".png"
      local fontTexture = self:GetChild("FontTexture", aPage)
      fontTexture:SetTexture(texturePath)
      fontTexture:SetSize(self.define.FontTextureCfg[i].w, self.define.FontTextureCfg[i].h)
      fontTexture:SetAnchorOffset(self.define.FontTextureCfg[i].offsetX, self.define.FontTextureCfg[i].offsetY)
    end
  end
end

function ShopARFactoryView:StopAnim()
  for i = 1, #self.pages do
    local aPage = self.pages[i]
    local cfgPage = self.define.pageList[i]
    local animList = self.define.tempAnimList
    local modelview = self:GetChild("ActorView", aPage)
    local actor = self:GetChild("ActorView", aPage):getActorBody()
    actor = tolua.cast(actor, "ActorBody")
    if actor and animList[i] and 0 < animList[i] then
      actor:stopAnimBySeqId(animList[i])
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelview:detachActorBody(actor)
      else
        actor:detachUIModelView(modelview)
      end
    end
  end
end

function ShopARFactoryView:ShowPageWithAnim(selectIndexs)
  self:UpdatePagePos(selectIndexs)
  self:ShowBgAnim()
  self:ShowUIAnim(selectIndexs)
end

function ShopARFactoryView:ShowBgAnim()
  self.bgView:deleteBackgroundEffect(self.define.bgEffect.path)
  self.bgView:addBackgroundEffect(self.define.bgEffect.path, self.define.bgEffect.posX, self.define.bgEffect.posY, self.define.bgEffect.posZ)
  self.actorBgView:deleteBackgroundEffect(self.define.actorEffect.path)
  self.actorBgView:addBackgroundEffect(self.define.actorEffect.path, self.define.actorEffect.posX, self.define.actorEffect.posY, self.define.actorEffect.posZ)
  self.selectBgView:deleteBackgroundEffect(self.define.selectEffect.path)
  self.selectBgView:addBackgroundEffect(self.define.selectEffect.path, self.define.selectEffect.posX, self.define.selectEffect.posY, self.define.selectEffect.posZ)
end

function ShopARFactoryView:ShowUIAnim(selectIndexs)
  local uiHanlder
  local alpha = 0
  
  local function uiAnim()
    self.title:Show()
    self.closeBtn:Show()
    self.FuncBtn:Show()
    for i = 1, #self.pages do
      local aPage = self.pages[i]
      if i == selectIndexs[2] then
        self:GetChild("TitleBgL", aPage):Show()
        self:GetChild("TitleNameL", aPage):Show()
      else
        self:GetChild("TitleBgS", aPage):Show()
        self:GetChild("TitleNameS", aPage):Show()
      end
      self:GetChild("TitleLine", aPage):Show()
      self:GetChild("FontTexture", aPage):Show()
    end
    alpha = alpha + 37
    if 255 < alpha then
      alpha = 255
    end
    self:GetChild("Name", self.title):SetBlendAlpha(string.format("%.2f", alpha / 255))
    self:GetChild("Icon", self.title):SetColor(255, 255, 255, alpha)
    self:GetChild("Bg", self.closeBtn):SetColor(255, 255, 255, alpha)
    self:GetChild("Fg", self.closeBtn):SetColor(255, 255, 255, alpha)
    self:GetChild("Bg", self.FuncBtn):SetColor(255, 255, 255, alpha)
    self:GetChild("Fg", self.FuncBtn):SetColor(255, 255, 255, alpha)
    for i = 1, #self.pages do
      local aPage = self.pages[i]
      self:GetChild("TitleBgL", aPage):SetColor(255, 255, 255, alpha)
      self:GetChild("TitleNameL", aPage):SetBlendAlpha(string.format("%.2f", alpha / 255))
      self:GetChild("TitleBgS", aPage):SetColor(255, 255, 255, alpha)
      self:GetChild("TitleNameS", aPage):SetBlendAlpha(string.format("%.2f", alpha / 255))
      self:GetChild("TitleLine", aPage):SetColor(255, 255, 255, alpha)
      self:GetChild("FontTexture", aPage):SetColor(255, 255, 255, alpha)
    end
    if 255 <= alpha then
      for i = 1, #self.pages do
        local aPage = self.pages[i]
        self:GetChild("ActorView", aPage):Show()
        if not self.define.pageList[i].isOpen then
          self:GetChild("Lock", aPage):Show()
        end
      end
      self:UpdatePagePos(selectIndexs)
      threadpool:kick(uiHanlder)
    end
  end
  
  self.title:Hide()
  self.closeBtn:Hide()
  self.FuncBtn:Hide()
  self.settingMenu:Hide()
  self.helpPanel:Hide()
  for i = 1, #self.pages do
    local aPage = self.pages[i]
    self:GetChild("TitleBgL", aPage):Hide()
    self:GetChild("TitleNameL", aPage):Hide()
    self:GetChild("TitleBgS", aPage):Hide()
    self:GetChild("TitleNameS", aPage):Hide()
    self:GetChild("ActorView", aPage):Hide()
    self:GetChild("Lock", aPage):Hide()
    self:GetChild("TitleLine", aPage):Hide()
    self:GetChild("FontTexture", aPage):Hide()
    if self.define.pageList[i].isOpen then
      self:GetChild("TitleBgL", aPage):SetTexUV("img_board_enterar_font")
      self:GetChild("TitleBgS", aPage):SetTexUV("img_board_enterar_font")
    else
      self:GetChild("TitleBgL", aPage):SetTexUV("img_board_enterar_font_g")
      self:GetChild("TitleBgS", aPage):SetTexUV("img_board_enterar_font_g")
    end
  end
  threadpool:delay(0.65, function()
    uiHanlder = threadpool:timer(2592000, 0.05, uiAnim, nil)
  end)
end

function ShopARFactoryView:ShowPage()
end

function ShopARFactoryView:OpenSettingMenu()
  local isShown = self.settingMenu:IsShown()
  if isShown then
    self.settingMenu:Hide()
  else
    self.settingMenu:Show()
  end
end

function ShopARFactoryView:OpenHelpPanel()
  local isShown = self.helpPanel:IsShown()
  if isShown then
    self.helpPanel:Hide()
  else
    self.helpPanel:Show()
    self:GetChild("BoxContent", self.helpPanel):SetText(GetS(20364), 106, 116, 143)
  end
end

function ShopARFactoryView:OpenSettingPanel(isOpenAnim)
  local isShown = self.settingPanel:IsShown()
  if isShown then
    self.settingPanel:Hide()
  else
    self.settingPanel:Show()
  end
  self:ChangeSettingPanelSwitchState(isOpenAnim)
end

function ShopARFactoryView:ChangeSettingPanelSwitchState(isOpenAnim)
  if isOpenAnim then
    self:GetChild("ContainerPageEffectSwitchDesc1", self.settingPanel):Hide()
    self:GetChild("ContainerPageEffectSwitchPoint1", self.settingPanel):Hide()
    self:GetChild("ContainerPageEffectSwitchDesc2", self.settingPanel):Show()
    self:GetChild("ContainerPageEffectSwitchPoint2", self.settingPanel):Show()
  else
    self:GetChild("ContainerPageEffectSwitchDesc1", self.settingPanel):Show()
    self:GetChild("ContainerPageEffectSwitchPoint1", self.settingPanel):Show()
    self:GetChild("ContainerPageEffectSwitchDesc2", self.settingPanel):Hide()
    self:GetChild("ContainerPageEffectSwitchPoint2", self.settingPanel):Hide()
  end
end

function ShopARFactoryView:MoveItem(selectIndexs)
  GetMusicManager():PlaySound2D("sounds/ar/Choose.ogg", 1)
  self.selectBgView:deleteBackgroundEffect(self.define.selectEffect.path)
  self.selectBgView:addBackgroundEffect(self.define.selectEffect.path, self.define.selectEffect.posX, self.define.selectEffect.posY, self.define.selectEffect.posZ)
  self:UpdatePagePos(selectIndexs)
end

function ShopARFactoryView:UpdateUseActionBtnView()
  if ARMotionCapture:GetSeatOpenState() then
    self.useActionBtn:Show()
    local yellowDot = self:GetChild("PermitPoint", self.useActionBtn)
    if CanCurUseRoleSupportARAction() then
      yellowDot:Hide()
    else
      yellowDot:Show()
    end
  else
    self.useActionBtn:Hide()
  end
end

function ShopARFactoryView:OpenDressGuidePanel(bool)
  bool = bool or false
  if bool then
    self.dress_guide_panel:Show()
  else
    self.dress_guide_panel:Hide()
  end
end

function ShopARFactoryView:OpenShadowMask(bool)
  bool = bool or false
  if bool then
    self.ShadowMaskView:Show()
  else
    self.ShadowMaskView:Hide()
  end
end

function ShopARFactoryView:DressGuideShowPage(pageIndex)
  for i = 1, self.define.maxPageIndex do
    getglobal("ShopARDressGuidePage" .. i):Hide()
  end
  getglobal("ShopARDressGuidePage" .. pageIndex):Show()
  if pageIndex == self.define.minPageIndex then
    getglobal("ShopARDressGuideTypeTxt"):SetText(GetS(self.define.text1))
  else
    getglobal("ShopARDressGuideTypeTxt"):SetText(GetS(self.define.text2))
    if pageIndex > self.define.minPageIndex and pageIndex < self.define.maxPageIndex then
      local textColor = self.define.text3Color
      getglobal("ShopARDressGuidePage" .. pageIndex .. "Text"):SetText(GetS(self.define.text3), textColor[1], textColor[2], textColor[3])
    end
  end
end

function ShopARFactoryView:SetPartText()
  local textColor = self.define.partTextColor
  getglobal("ShopARDressGuidePage1Tag1Text"):SetText(GetS(self.define.part1Text), textColor[1], textColor[2], textColor[3])
  getglobal("ShopARDressGuidePage1Tag2Text"):SetText(GetS(self.define.part2Text), textColor[1], textColor[2], textColor[3])
end

function ShopARFactoryView:ShowBottomBtn(isShow, isHavaMiniP)
  if isShow then
    if GetClientInfo():isPC() then
      self.dancePcStartBtn:Show()
      self.dancePcTips:Show()
      self.danceStartBtn:Hide()
      self.danceDiyBtn:Hide()
      self.createTempleteBtn:Hide()
      self:RefreshBottomRedTag()
    else
      self.dancePcStartBtn:Hide()
      self.dancePcTips:Hide()
      self.danceStartBtn:Show()
      self.danceDiyBtn:Show()
    end
    if GetClientInfo():isHarmony() then
      self.createTempleteBtn:Show()
    end
    if isHavaMiniP then
      self.dancePcMiniPBtn:Show()
    else
      self.dancePcMiniPBtn:Hide()
    end
  else
    self.danceStartBtn:Hide()
    self.danceDiyBtn:Hide()
    self.dancePcStartBtn:Hide()
    self.dancePcTips:Hide()
  end
end

function ShopARFactoryView:RefreshBottomRedTag()
  if getkv("ShopARFactoryBottomStart") then
    self.dancePcStartRedTag:Hide()
  else
    self.dancePcStartRedTag:Show()
  end
end

function ShopARFactoryView:OpenDanceGuidePanel(bool)
  bool = bool or false
  if bool then
    self.dance_guide_panel:Show()
  else
    self.dance_guide_panel:Hide()
  end
end

function ShopARFactoryView:DanceGuideShowPage(index)
  if index == 1 then
    self.danceImg1:Show()
    self.danceImg2:Hide()
    self.danceTypeTxt:SetText(GetS(20367))
    self.danceDotSelect:SetPoint("left", "ShopARDanceGuideImg", "right", 12, 18)
    self.danceImgDesc2:SetPoint("topleft", "ShopARDanceGuideImg", "bottomleft", 182, -153)
  else
    self.danceImg1:Hide()
    self.danceImg2:Show()
    self.danceTypeTxt:SetText(GetS(20366))
    self.danceDotSelect:SetPoint("left", "ShopARDanceGuideImg", "right", 12, -12)
    self.danceImgDesc2:SetPoint("topleft", "ShopARDanceGuideImg", "bottomleft", 233, -320)
  end
end

function ShopARFactoryView:OpenARHelpFrame(bool)
  if bool then
    self.helpFrame:Show()
  else
    self.helpFrame:Hide()
  end
end

function ShopARFactoryView:SetHelpFrameTxt(param)
  if param == nil then
    return
  end
  self.helpFrameTitle:SetText(param.textTitle)
  self.helpFrameContent:SetText(param.textContent)
end

function ShopARFactoryView:RefreshTestBtn()
  local env = get_game_env()
  local testUin = {
    [204887158] = true,
    [204914649] = true,
    [205075351] = true
  }
  if testUin[AccountManager:getUin()] or env == 1 then
    self:GetChild("ARMotionCaptureBtn"):Hide()
    self:GetChild("HuaweiARTestBtn"):Hide()
  else
    self:GetChild("ARMotionCaptureBtn"):Hide()
    self:GetChild("HuaweiARTestBtn"):Hide()
  end
end

function ShopARFactoryView:OpenImportMinipAvatar(switch, miniPNums, miniPData)
  if switch then
    self.importMiniPAvatar:Show()
    if miniPNums < 1 then
      self.importMiniPAvatarEmpty:Show()
      self.importMiniPAvatarContent:Hide()
    else
      self.importMiniPAvatarEmpty:Hide()
      self.importMiniPAvatarContent:Show()
      self:RefreshMiniPAvatar(miniPNums, miniPData)
    end
  else
    self.importMiniPAvatar:Hide()
  end
end

function ShopARFactoryView:DownloadCoverPng(pic, url)
  local tmpPath = g_download_root .. "shoparfactory_minipcover_" .. ns_advert.func.trimUrlFile(url) .. ".tmp"
  local szFilepath = g_download_root .. "shoparfactory_minipcover_" .. ns_advert.func.trimUrlFile(url) .. "_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    local function downloadPng_cb()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      
      pic:ReleaseTexture(szFilepath)
      pic:SetTexture(szFilepath)
    end
    
    ns_http.func.downloadPng(url, tmpPath, nil, nil, downloadPng_cb)
  else
    pic:ReleaseTexture(szFilepath)
    pic:SetTexture(szFilepath)
  end
end

function ShopARFactoryView:RefreshMiniPAvatar(miniPNums, miniPData)
  if 6 < miniPNums then
    self.importMiniPAvatarSlideP:SetHeight(math.floor((miniPNums + 2) / 3) * 206)
  else
    self.importMiniPAvatarSlideP:SetHeight(480)
  end
  local box, boxPic, boxName
  for i = 1, self.define.importMiniPAvatarMaxNum do
    box = self:GetChild("Box" .. i, self.importMiniPAvatarContent)
    if miniPNums < i then
      if box then
        box:Hide()
      end
    else
      if not box then
        box = UIFrameMgr:CreateFrameByTemplate("Frame", self.importMiniPAvatarContent:GetName() .. "Box" .. i, "ShopARFactoryMiniPCoverTemplate", self.importMiniPAvatarContent:GetName())
        if box then
          box:SetPoint("topleft", self.importMiniPAvatarSlideP:GetName(), "topleft", (i - 1) % 3 * 185, math.floor((i - 1) / 3) * 206)
          self:GetChild("Grid", box):SetClientID(i)
        end
      end
      boxPic = self:GetChild("GridPic", box)
      self:DownloadCoverPng(boxPic, miniPData[i].thumb_url)
      boxName = self:GetChild("GridName", box)
      local title = miniPData[i].title
      if 21 < #title then
        title = string.sub(title, 1, 21) .. "..."
      end
      boxName:SetText(title)
      box:Show()
    end
  end
end
