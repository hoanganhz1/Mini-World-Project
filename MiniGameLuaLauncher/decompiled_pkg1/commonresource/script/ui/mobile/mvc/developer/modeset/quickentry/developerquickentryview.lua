local DeveloperQuickEntryView = Class("DeveloperQuickEntryView", ClassList.UIBaseView)

function DeveloperQuickEntryView:Create(param)
  return ClassList.DeveloperQuickEntryView.new(param)
end

function DeveloperQuickEntryView:Init()
  self.player = self:GetChild("Player")
  self.entrybtns = self:GetChild("EntryBtns")
  self.shortbtns = self:GetChild("CutShortBtns")
  self.creatorLv = self:GetChild("PlayerCreator")
  self.creatorLvtxt = self:GetChild("PlayerCreatorLv")
  self.becomeCreatorBtn = self:GetChild("PlayerBecomeCreatorBtn")
  self.WorkSapceMore = self:GetChild("WorkSapceNotExist")
  self.WorkSapceinfoBtn = self:GetChild("WorkSapceExist")
  self.WorkSapceBg = self:GetChild("WorkSapceExistBg")
  self.WorkSapceName = self:GetChild("WorkSapceExistName")
  self.WorkSapceTip = self:GetChild("WorkSapceExistTip")
  self.progressWidth = 190
  self.env = GetIWorldConfig():getGameData("game_env") or 0
end

function DeveloperQuickEntryView:InitBtns()
  local function createTab(index, templateName, parent)
    local typeName = "Button"
    
    local widgetName = parent:GetName() .. "Btn" .. index
    local parentName = parent:GetName()
    local widget = self:GetChild("Btn" .. index, parent)
    widget = widget or UIFrameMgr:CreateFrameByTemplate(typeName, widgetName, templateName, parentName)
    widget:Show()
    return widget
  end
  
  local templateName = "QuickEntryTemplate"
  local offsetX = 0
  local firstIndex = 1
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    firstIndex = 6
  end
  if 1 < firstIndex then
    for index = 1, firstIndex - 1 do
      local widget = self:GetChild("Btn" .. index, self.entrybtns)
      if widget then
        widget:Hide()
      end
    end
  end
  for i = firstIndex, #self.define.quickEntry do
    local btnDef = self.define.quickEntry[i]
    local btn = createTab(i, templateName, self.entrybtns)
    btn:SetClientID(self.define.quickEntry[i].clientID)
    self:GetChild("Icon", btn):SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    self:GetChild("Icon", btn):SetTexUV(self.define.quickEntry[i].icon)
    self:GetChild("Name", btn):SetText(self.define.quickEntry[i].name)
    btn:SetPoint("topleft", self.entrybtns:GetName(), "topleft", offsetX, 0)
    offsetX = offsetX + 126
    if i == 7 and not isAbroadEvn() then
      btn:Hide()
    end
  end
  templateName = "ShortCutTemplate"
  offsetX = 0
  for i = 1, #self.define.shortCut do
    local btnDef = self.define.shortCut[i]
    if btnDef.clientID == 3 then
    else
      local btn = createTab(i, templateName, self.shortbtns)
      btn:SetClientID(self.define.shortCut[i].clientID)
      local icon = self:GetChild("Icon", btn)
      SetItemIcon(icon, self.define.shortCut[i].icon)
      self:GetChild("Name", btn):SetText(self.define.shortCut[i].name)
      btn:SetPoint("topleft", self.shortbtns:GetName(), "topleft", offsetX, 0)
      offsetX = offsetX + 126
    end
  end
end

function DeveloperQuickEntryView:SetPlayerInfo()
  HeadCtrl:CurrentHeadIcon(self.player:GetName() .. "Head")
  HeadFrameCtrl:CurrentHeadFrame(self.player:GetName() .. "HeadBkg")
  local uin = GetMyUin()
  local nickname = ReplaceFilterString(AccountManager:getNickName())
  local nameTxt = self:GetChild("PlayerName")
  nameTxt:SetText(AccountManager:getBlueVipIconStr(uin) .. nickname)
end

function DeveloperQuickEntryView:ShowPlayerWorkSpaceInfo(bshow, bjoin, info)
  if not bshow or not GetInst("WorkSpaceDataManager"):isOpen() then
    self.WorkSapceMore:Hide()
    self.WorkSapceinfoBtn:Hide()
  elseif not bjoin then
    self.WorkSapceMore:Show()
    self.WorkSapceinfoBtn:Hide()
  else
    self.WorkSapceMore:Hide()
    self.WorkSapceinfoBtn:Show()
    self.WorkSapceName:SetText(string.format("%s", info.workName))
    self.WorkSapceTip:Hide()
    local namewidth = self.WorkSapceName:GetTextExtentWidth(string.format("%s", info.workName)) or 110
    self.WorkSapceBg:SetSize(namewidth + 45, 31)
    self.WorkSapceinfoBtn:SetSize(namewidth + 45 + 40, 50)
    GetInst("WorkSpaceDataManager"):ReqQueryDetail(info.workSpaceId, function(ret, data)
      if ret and CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and ret.data and ret.data.join_time then
        local now = os.time()
        local interval = now - tonumber(ret.data.join_time)
        local day = math.ceil(interval / 60 / 60 / 24)
        self.WorkSapceTip:Show()
        self.WorkSapceTip:SetText(string.format("\229\183\178\229\138\160\229\133\165%s\229\164\169", day))
      end
    end)
  end
end

function DeveloperQuickEntryView:SetCreatorInfo()
  self.creatorLv:Hide()
  self.becomeCreatorBtn:Hide()
end

function DeveloperQuickEntryView:SetPopularity()
end

function DeveloperQuickEntryView:UpdateMapShareState(state)
  local mapsharebtnName = getglobal("DeveloperQuickEntryEntryBtnsBtn7Name")
  if state == self.define.mapShareState.notShare then
    if if_show_uploadmap_new() then
      mapsharebtnName:SetText(GetS(181101))
    else
      mapsharebtnName:SetText(GetS(25800))
    end
  elseif state == self.define.mapShareState.shared then
    if if_show_uploadmap_new() then
      mapsharebtnName:SetText(GetS(181102))
    else
      mapsharebtnName:SetText(GetS(30005))
    end
  elseif state == self.define.mapShareState.check then
    mapsharebtnName:SetText(GetS(32037))
  else
    mapsharebtnName:SetText(GetS(32038))
  end
end
