local ShareArchiveView = Class("ShareArchiveView", ClassList.UIBaseView)

function ShareArchiveView:Create(param)
  return ClassList.ShareArchiveView.new(param)
end

function ShareArchiveView:Init(param)
  self:InitTickBtn()
  self.widget = {}
  self.widget.box = self:GetChild("Box")
  self.widget.boxPlane = self:GetChild("BoxPlane")
  self.widget.boxLeft = self:GetChild("BoxLeft")
  self.widget.name = self:GetChild("BoxLeftNameEdit")
  self.widget.desc = self:GetChild("BoxLeftDescBoxDescEdit")
  self.widget.descslider = self:GetChild("BoxLeftDescBox")
  self.widget.descplane = self:GetChild("BoxLeftDescBoxPlane")
  self.widget.descTitle = self:GetChild("BoxLeftDescTitle")
  self.widget.richtext = self:GetChild("BoxLeftDescBoxContent")
  self.widget.pic = self:GetChild("BoxLeftPic")
  self.widget.labelName = self:GetChild("BoxLeftLabelBtnName")
  self.widget.openName = self:GetChild("UploadTipTypeBtnName")
  self.widget.templateTickBtn = self:GetChild("BottomTemplate")
  self.widget.templateSetBtn = self:GetChild("BottomSetBtn")
  self.widget.ToolBtn = self:GetChild("BottomToolBtn")
  self.widget.templateTypeBtn = getglobal("ArchiveTemplateSetFrameTypeBtn")
  self.widget.chargeTitle = getglobal("ArchiveTemplateSetFrameChargeTitle")
  self.widget.chargeBtn = getglobal("ArchiveTemplateSetFrameChargeBtn")
  self.widget.chargeBtn:Disable()
  self.widget.bottomUploadTip = self:GetChild("UploadTip")
  self.widget.bottomUploadTipClose = self:GetChild("UploadTipFrame")
  self.widget.picUI = self:GetChild("BoxLeftPic")
  self.widget.picUIClose = self:GetChild("BoxLeftDeleteCoverBtn")
  self.widget.picBoard = self:GetChild("BoxLeftBoard")
  self.widget.picBoardText = self:GetChild("BoxLeftBoardText")
  self.widget.coverBtn = self:GetChild("BoxLeftCoverBtn")
  self.widget.coverBtnName = self:GetChild("BoxLeftCoverBtnName")
  self.widget.addMoreBtn = self:GetChild("BoxLeftAddMoreBtn")
  self.widget.covertip = self:GetChild("BoxLeftPicExplain")
  self.widget.covertip2 = self:GetChild("BoxLeftPicTip2")
  self.widget.covertipIcon2 = self:GetChild("BoxLeftPicTipIcon2")
  self.widget.descLine = self:GetChild("BoxLeftDescLine")
  self.widget.bottomOKBtn = self:GetChild("BottomOKBtn")
  self.widget.shareToolBtnIcon = self:GetChild("BottomToolBtnIcon")
  self.widget.topicTitle = self:GetChild("BoxLeftTopicTitle")
  self.widget.topicAddButton = self:GetChild("BoxLeftAddTopicBtn")
  self.widget.topicButton = self:GetChild("BoxLeftTopicBtn")
  self.widget.topicButtonName = self:GetChild("BoxLeftTopicBtnName")
  self.widget.topicBindingButton = self:GetChild("BoxLeftBindingBtn")
  self.widget.topicButtonTipbg = self:GetChild("BoxLeftTopicBtnTipbg")
  self.widget.topicButtonTipText = self:GetChild("BoxLeftTopicBtnTipText")
  self.widget.topicLinkButton = self:GetChild("BoxLeftTopicLinkBtn")
  self.widget.topicLinkText = self:GetChild("BoxLeftTopicLinkText")
end

function ShareArchiveView:InitTickBtn()
  local btnUIName = {
    "BottomAgreement",
    "UploadTipVideo",
    "BottomTemplate",
    "UploadTipDefaultQMusic",
    "UploadTipDefaultChat"
  }
  for i = 1, #self.define.TickBtnCfg do
    local name = self:GetChild(btnUIName[i] .. "Name")
    name:SetText(self.define.TickBtnCfg[i].txtName, 61, 69, 70)
  end
end

function ShareArchiveView:InitNameEditMaxChar(nameMax)
  self.widget.name:setMaxChar(nameMax * 3)
end

function ShareArchiveView:InitDescEditMaxChar(DescMax)
  self.widget.desc:setMaxChar(DescMax * 3)
end

function ShareArchiveView:OnFocusDescEdit()
  self.widget.richtext:Hide()
end

function ShareArchiveView:UpdateWarning(tempType)
  local index = 1
  if tempType and tempType == 2 then
    index = 2
  end
  local WarningDesc = self.define.WarningDesc[index]
  for i = 1, #WarningDesc do
    local warning = getglobal("ArchiveTemplateSetFrameWarn" .. i .. "Desc")
    warning:SetText(WarningDesc[i])
  end
end

function ShareArchiveView:UpdateTickBtn(TickBtnStateList)
  if TickBtnStateList then
    local btnUIName = {
      "BottomAgreement",
      "UploadTipVideo",
      "BottomTemplate",
      "UploadTipDefaultQMusic",
      "UploadTipDefaultChat"
    }
    for i = 1, #self.define.TickBtnCfg do
      local tick = self:GetChild(btnUIName[i] .. "Tick")
      if TickBtnStateList[i] then
        tick:Show()
        if i == 3 then
          self.widget.templateSetBtn:Show()
        end
      else
        tick:Hide()
        if i == 3 then
          self.widget.templateSetBtn:Hide()
        end
      end
    end
    local isShowSocal = false
    if GetInst("QQMusicPlayerManager") then
      isShowSocal = GetInst("QQMusicPlayerManager"):IsMapPartySettingOpened()
    end
    self.widget.bottomUploadTip:SetHeight(210)
    if isShowSocal then
      self.widget.bottomUploadTip:SetHeight(240)
      self:GetChild(btnUIName[4]):Show()
    else
      self.widget.bottomUploadTip:SetHeight(210)
      self:GetChild(btnUIName[4]):Hide()
    end
  end
end

function ShareArchiveView:UpdatePic(worldInfo, worldMap)
  if sa_ImagePackerManager:HaveCoverPic() then
    self.widget.picUIClose:Show()
    self.widget.picBoard:Show()
    self.widget.picBoardText:Show()
  else
    self.widget.picUIClose:Hide()
    self.widget.picBoard:Hide()
    self.widget.picBoardText:Hide()
  end
  if worldInfo then
    local checkwid = worldInfo.fromowid
    if checkwid == 0 then
      checkwid = worldInfo.worldid
    end
    local b_breakLaw = false
    if not BreakLawMapControl:IsMapBreakLaw(checkwid) and not IsMapNeadAppeal(checkwid) and worldInfo.opensvr ~= 2 then
      if getglobal("MiniWorksFrame"):IsShown() and CurArchiveMap then
        GetMapThumbnail(CurArchiveMap, "ShareArchiveBoxLeftPic")
      elseif worldMap and worldMap.download_thumb_md5_ban and worldMap.download_thumb_md5_ban ~= "" then
        b_breakLaw = true
      else
        Snapshot:updateSnapshotInfo(worldInfo.worldid)
        local huires = Snapshot:getSnapshotTexture(worldInfo.worldid)
        self.widget.pic:SetTextureHuires(huires)
        self:ShowCoverTip(false)
      end
    else
      b_breakLaw = true
    end
    if b_breakLaw then
      self.widget.pic:SetTexture("ui/snap_jubao.png")
      self:ShowCoverTip(true)
      if IsMapNeadAppeal(checkwid) then
        local mapAppealStatus = MapAppealStatus(checkwid)
        if mapAppealStatus == 0 then
          self.widget.pic:SetTexture("ui/snap_empty.png")
          self:ShowCoverTip(false)
        end
      end
    end
  end
end

function ShareArchiveView:Refresh(worldid, name, desc, open, maxchar)
  self.widget.name:SetText(name)
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(desc, maxchar)
  self:SetDescText(text_final)
  self:ReFreshDescInputText(tostring(length) .. "/" .. tostring(maxchar))
  self.widget.openName:SetText(self.define.OpenType[open])
  if ShowTranslateBtn("mapshare_name", worldid) then
    ShowTranslateTextState("mapshare_name", worldid)
  end
  if ShowTranslateBtn("mapshare_desc", worldid) then
    ShowTranslateTextState("mapshare_desc", worldid)
  end
end

function ShareArchiveView:SetDescText(text)
  self.widget.desc:SetText(text)
  self.widget.richtext:SetText(text)
  local lines = self.widget.richtext:GetTextLines()
  if 3 < lines then
    self.widget.descslider:setDealMsg(true)
  else
    self.widget.descslider:setDealMsg(false)
    lines = 3
  end
  local height = lines * 28
  self.widget.descplane:SetSize(600, height)
  if "" == text then
    self.widget.richtext:Show()
    self.widget.richtext:SetText(GetS(25758), 185, 185, 185)
  else
    self.widget.richtext:Hide()
  end
end

function ShareArchiveView:ShowTemplateSetBtn(bHide, FixedTemplate)
  if bHide then
    self.widget.templateTickBtn:Hide()
  else
    self.widget.templateTickBtn:Enable()
    self.widget.templateTypeBtn:Enable()
    self.widget.templateSetBtn:Enable()
    self.widget.templateTickBtn:Show()
    if FixedTemplate == 2 then
      self.widget.templateTickBtn:Disable()
      self.widget.templateTypeBtn:Disable()
      self.widget.templateSetBtn:Disable()
    end
    local isShowSocal = false
    if GetInst("QQMusicPlayerManager") then
      isShowSocal = GetInst("QQMusicPlayerManager"):IsMapPartySettingOpened()
    end
    if isShowSocal then
      GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "OpenMusicPlayer", "view")
      GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "OpenChatBubble", "view")
    end
  end
end

function ShareArchiveView:ShowChargeType(bHide)
  if bHide then
    self.widget.chargeBtn:Hide()
    self.widget.chargeTitle:Hide()
  else
    self.widget.chargeBtn:Show()
    self.widget.chargeTitle:Show()
  end
end

function ShareArchiveView:ShowUploadTip(bshow)
  if bshow then
    self.widget.bottomUploadTip:Show()
    self.widget.bottomUploadTipClose:Show()
  else
    self.widget.bottomUploadTip:Hide()
    self.widget.bottomUploadTipClose:Hide()
  end
end

function ShareArchiveView:ShowCoverBtn(bshow)
  if bshow then
    self.widget.coverBtn:Show()
  else
    self.widget.coverBtn:Hide()
    self.widget.addMoreBtn:Hide()
    self.widget.covertip2:Hide()
    self.widget.covertipIcon2:Hide()
  end
end

function ShareArchiveView:ShowAddMoreBtn(bshow)
  if bshow and self.widget.coverBtn:IsShown() then
    self.widget.addMoreBtn:Show()
  else
    self.widget.addMoreBtn:Hide()
  end
end

function ShareArchiveView:IsAddMoreBtnShown()
  return self.widget.addMoreBtn:IsShown()
end

function ShareArchiveView:EnableAddMoreBtn()
  self.widget.addMoreBtn:Enable()
end

function ShareArchiveView:DisableAddMoreBtn()
  self.widget.addMoreBtn:Disable()
end

function ShareArchiveView:ShowCoverTip(bshow)
  if bshow then
    self.widget.covertip:Show()
  else
    self.widget.covertip:Hide()
  end
end

function ShareArchiveView:ShowCoverTip2(b_show)
  if b_show then
    self.widget.covertip2:Show()
    self.widget.covertipIcon2:Show()
  else
    self.widget.covertip2:Hide()
    self.widget.covertipIcon2:Hide()
  end
end

function ShareArchiveView:ReFreshDescInputText(text)
  self.widget.descLine:SetText(text)
end

function ShareArchiveView:UpdateOKBtn(bupdate)
  if bupdate then
    getglobal(self.widget.bottomOKBtn:GetName() .. "Name"):SetText(GetS(30005))
  else
    getglobal(self.widget.bottomOKBtn:GetName() .. "Name"):SetText(GetS(3922))
  end
end

function ShareArchiveView:ShowCoverPic(thumb_path, b_show_addmorebtn)
  self.widget.picUI:ReleaseTexture(thumb_path)
  self.widget.picUI:SetTexture(thumb_path)
  self.widget.picUIClose:Show()
  self:ShowAddMoreBtn(b_show_addmorebtn)
end

function ShareArchiveView:SetCoverBtnName(b_had)
  if b_had then
    self.widget.coverBtnName:SetText(GetS(25802))
  else
    self.widget.coverBtnName:SetText(GetS(25759))
  end
end

function ShareArchiveView:UpdateIntroPics(list, worldMap)
  local p = "BoxLeftIntroPicFrame"
  for i = 1, 9 do
    local picUIBkg = p .. tostring(i) .. "Bkg"
    local picUI = p .. tostring(i) .. "Pic"
    local picUIClose = p .. tostring(i) .. "DeleteBtn"
    local picUIExplain = p .. tostring(i) .. "PicExplain"
    if i <= #list then
      local b_breakLaw = false
      if worldMap and worldMap.intropics[i] then
        local download_thumb_name_ban = worldMap.intropics[i].name_ban
        if download_thumb_name_ban and download_thumb_name_ban ~= "" then
          b_breakLaw = true
        end
      end
      if b_breakLaw then
        self:GetChild(picUIBkg):Show()
        self:GetChild(picUI):Show()
        self:GetChild(picUIClose):Show()
        self:GetChild(picUIExplain):Show()
        self:GetChild(picUI):SetTexture("ui/snap_jubao.png")
      else
        self:GetChild(picUIBkg):Show()
        self:GetChild(picUI):Show()
        self:GetChild(picUIClose):Show()
        self:GetChild(picUIExplain):Hide()
        self:GetChild(picUI):ReleaseTexture(list[i])
        self:GetChild(picUI):SetTexture(list[i])
      end
    else
      self:GetChild(picUIBkg):Hide()
      self:GetChild(picUI):Hide()
      self:GetChild(picUIClose):Hide()
      self:GetChild(picUIExplain):Hide()
    end
  end
end

function ShareArchiveView:UpdateSliderFrame(list)
  local y = 556
  local offsetY = 556
  self.widget.box:setDealMsg(true)
  if 0 == #list then
    self.widget.box:setDealMsg(false)
  elseif 1 <= #list and #list <= 3 then
    y = 646
  elseif 4 <= #list and #list <= 6 then
    y = 776
  elseif 7 <= #list and #list <= 9 then
    y = 916
  else
    y = 556
  end
  self.widget.boxPlane:SetSize(1150, y)
  self.widget.boxLeft:SetSize(1150, y)
  offsetY = y - offsetY
  self.widget.box:setCurOffsetY(-offsetY)
end

function ShareArchiveView:EnableSliderFrame()
  self.widget.box:setDealMsg(true)
end

function ShareArchiveView:DisableSliderFrame()
  self.widget.box:setDealMsg(false)
end

function ShareArchiveView:UpdateTopicOpen(b_open)
  if b_open then
    self.widget.topicTitle:Show()
    self.widget.topicLinkText:Show()
    self.widget.topicLinkButton:Show()
    self.widget.descTitle:SetPoint("topleft", "ShareArchiveBoxLeftNameTitle", "bottomleft", 0, 185)
  else
    self.widget.topicTitle:Hide()
    self.widget.topicAddButton:Hide()
    self.widget.topicButton:Hide()
    self.widget.topicBindingButton:Hide()
    self.widget.topicLinkText:Hide()
    self.widget.topicLinkButton:Hide()
    self.widget.descTitle:SetPoint("topleft", "ShareArchiveBoxLeftNameTitle", "bottomleft", 0, 115)
  end
end

function ShareArchiveView:UpdateTopicBtn(topicInfo)
  if topicInfo and self.define.TopicStatus.Illegal ~= topicInfo.status then
    self.widget.topicAddButton:Hide()
    self.widget.topicButton:Show()
    if topicInfo.content then
      local flag = GetInst("TempMapInterface"):GetTopicFlag()
      local text_width = self.widget.topicButtonName:GetTextExtentWidth(flag .. " " .. topicInfo.content .. " " .. flag) + 20
      self.widget.topicButtonName:SetWidth(text_width)
      local btton_width = 20 + text_width + 10 + 30 + 10 - 20
      self.widget.topicButton:SetWidth(btton_width)
      self.widget.topicBindingButton:SetWidth(btton_width)
      self.widget.topicButtonName:SetText(flag .. " " .. topicInfo.content .. " " .. flag)
      self.widget.topicLinkText:SetPoint("left", self.widget.topicButton:GetName(), "left", btton_width + 30, 0)
    end
    if topicInfo.status then
      local b_hotTopic = self:IsHotTopic(topicInfo)
      self:UpdateTopicBtnExamine(topicInfo.status, b_hotTopic)
    end
  else
    self.widget.topicAddButton:Show()
    self.widget.topicButton:Hide()
    local btton_width = self.widget.topicAddButton:GetWidth()
    self.widget.topicBindingButton:SetWidth(btton_width)
    self.widget.topicLinkText:SetPoint("left", self.widget.topicAddButton:GetName(), "left", btton_width + 30, 0)
  end
end

function ShareArchiveView:UpdateTopicBtnExamine(state, b_hotTopic)
  if self.define.TopicStatus.None == state or self.define.TopicStatus.Examined == state then
    self.widget.topicButtonTipbg:Show()
    self.widget.topicButtonTipText:Show()
  elseif self.define.TopicStatus.Legal == state then
    self.widget.topicButtonTipbg:Hide()
    self.widget.topicButtonTipText:Hide()
  else
    self.widget.topicButtonTipbg:Hide()
    self.widget.topicButtonTipText:Hide()
  end
  if b_hotTopic then
    self.widget.topicButtonTipbg:Hide()
    self.widget.topicButtonTipText:Hide()
  end
end

function ShareArchiveView:UpdateTopicGotoBtn(cfg)
  local text = GetS("25785")
  if cfg and 1 == cfg.type then
    text = cfg.text
  end
  local obj = self.widget.topicLinkText
  local tempBtnSizeAdd = 4
  local scy = 24 / obj:GetTextExtentHeight(text)
  obj:SetText(text)
  obj:SetSize(obj:GetTextExtentWidth(text) * scy + tempBtnSizeAdd, 24)
end

function ShareArchiveView:IsHotTopic(topicInfo)
  local b_hot = false
  if ns_version.active_hottopic then
    for key, value in pairs(ns_version.active_hottopic) do
      if type(value) ~= "number" and value.content == topicInfo.content then
        b_hot = true
        break
      end
    end
  end
  return b_hot
end

function ShareArchiveView:ShowBindingBtn(b_show)
  if b_show then
    self.widget.topicBindingButton:Show()
  else
    self.widget.topicBindingButton:Hide()
  end
end

local ShareArchiveDropDownCtrl1 = Class("ShareArchiveDropDownCtrl1")
local instance

function ShareArchiveDropDownCtrl1:GetInst()
  if instance == nil then
    instance = ClassList.ShareArchiveDropDownCtrl1.instance()
  end
  return instance
end

function ShareArchiveDropDownCtrl1:Init()
  self.define = {}
  self.registerList = {}
  self.curDropBtnUI = ""
  self.listFrameUI = "ShareArchiveDropDownListFrame"
  self.listFrame = getglobal(self.listFrameUI)
  self.maxItemNum = 10
  self.itemList = {}
  for i = 1, self.maxItemNum do
    local itemName = self.listFrameUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, "ShareArchiveDropDownListItem1", self.listFrameUI)
    if item then
      item:SetClientID(i)
      local node = {}
      node.item = item
      node.itemName = getglobal(itemName .. "Name")
      node.checked = getglobal(itemName .. "Checked")
      node.itemDesc = getglobal(itemName .. "Desc")
      table.insert(self.itemList, node)
    end
  end
end

function ShareArchiveDropDownCtrl1:Register(param, labeltext)
  if param and param.DropBtnUI and param.list then
    self.registerList = param
    getglobal(param.DropBtnUI .. "Name"):SetText(labeltext)
  else
    print("ShareArchiveDropDownCtrl1:Register:param error:")
  end
end

function ShareArchiveDropDownCtrl1:Open(DropBtnUI, curIndex, tSize)
  if self:IsShown() then
    self:Close()
    return
  end
  tSize = tSize or {w = 164, h = 50}
  curIndex = curIndex or 1
  self.listFrame:Show()
  self.curDropBtnUI = DropBtnUI
  local param = self.registerList
  local list = param.list
  for i = 1, self.maxItemNum do
    local node = self.itemList[i]
    if i <= #list then
      node.item:Show()
      node.itemName:SetText(GetS(list[i].nameId))
      node.itemDesc:SetText("")
      if 4 == list[i].WorldType then
        node.itemDesc:SetText(GetS(6107) .. ":" .. GetS(3807))
      elseif 5 == list[i].WorldType then
        node.itemDesc:SetText(GetS(6107) .. ":" .. GetS(3806))
      end
      if i == curIndex then
        node.checked:Show()
        node.itemName:SetTextColor(255, 255, 255)
        node.itemDesc:SetTextColor(255, 255, 255)
      else
        node.checked:Hide()
        node.itemName:SetTextColor(185, 185, 185)
        node.itemDesc:SetTextColor(185, 185, 185)
      end
      if tSize then
        node.item:SetSize(tSize.w, tSize.h)
      end
    else
      node.item:Hide()
    end
  end
  self:SetItemPosition(DropBtnUI)
end

function ShareArchiveDropDownCtrl1:Close()
  self.listFrame:Hide()
end

function ShareArchiveDropDownCtrl1:IsShown()
  return self.listFrame:IsShown()
end

function ShareArchiveDropDownCtrl1:ItemOnClick()
  local index = this:GetClientID()
  local param = self.registerList
  local DropBtnUI = param.DropBtnUI
  local callbackItemClick = param.callbackItemClick
  if callbackItemClick then
    callbackItemClick(index, DropBtnUI)
  end
  self:Close()
end

function ShareArchiveDropDownCtrl1:RefreshBtnName(index)
  local param = self.registerList
  local DropBtnUI = param.DropBtnUI
  getglobal(DropBtnUI .. "Name"):SetText(GetS(param.list[index].nameId))
end

function ShareArchiveDropDownCtrl1:SetItemPosition(btnName)
  local x = 0
  local y = -5
  local offsetY = 45
  for i = 1, self.maxItemNum do
    if i <= #self.itemList then
      local item = self.itemList[i].item
      item:SetPoint("top", btnName, "bottom", 0, y)
      y = y + offsetY
    end
  end
end

function Name1_OnClick(agr1, agr2, agr3)
  GetInst("UIManager"):GetCtrl("ShareArchive"):ShowAgreement()
end

function Name2_OnClick(agr1, agr2, agr3)
  GetInst("UIManager"):GetCtrl("ShareArchive"):OpenSafeTipFrame()
end
