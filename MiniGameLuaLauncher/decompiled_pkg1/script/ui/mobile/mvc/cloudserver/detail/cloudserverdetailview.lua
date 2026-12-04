local CloudServerDetailView = Class("CloudServerDetailView", ClassList.UIBaseView)

function CloudServerDetailView:Create(param)
  return ClassList.CloudServerDetailView.new(param)
end

function CloudServerDetailView:Init()
  self.headicon = getglobal("CloudServerDetailInfoIcon")
  self.picture = getglobal("CloudServerDetailInfoPic")
  self.name = getglobal("CloudServerDetailInfoName")
  self.mininumber = getglobal("CloudServerDetailInfoMiniNumber")
  self.typeicon = getglobal("CloudServerDetailInfoTypeIcon")
  self.typename = getglobal("CloudServerDetailInfoTypeName")
  self.serverid = getglobal("CloudServerDetailInfoServerID")
  self.lastlogin = getglobal("CloudServerDetailInfoLastLogin")
  self.desc = getglobal("CloudServerDetailInfoDesc")
  self.enter_btn = getglobal("CloudServerDetailInfoEnterMapBtn")
  self.colloc_btn_icon = getglobal("CloudServerDetailInfoCollocBtnIcon")
  self.colloc_number = getglobal("CloudServerDetailInfoCollocBtnName")
  self.reportBtn = getglobal("CloudServerDetailInfoReportBtn")
  self.violationBtn = getglobal("CloudServerDetailInfoViolationBtn")
  self.violationBtnTxt = getglobal("CloudServerDetailInfoViolationBtnTxt")
  self.ReportGroup = {
    CloudServerDetailInfo = {oID = "-"},
    CloseBtn = {oID = "Close", cid = false},
    CollocBtn = {oID = "MapCollect"},
    LookGameBtn = {oID = "Maplookup"},
    CopyServerID = {
      oID = "CloudIdDuplicate"
    },
    EnterMapBtn = {oID = "JoinButton"}
  }
  local parent = "CloudServerDetailInfo"
  local uiname = ""
  for key, value in pairs(self.ReportGroup) do
    uiname = value.oID == "-" and key or parent .. key
    self.ReportGroup[key].uiObj = getglobal(uiname)
  end
end

function CloudServerDetailView:Refresh()
  local cid = self.define.Fromowid
  for key, value in pairs(self.ReportGroup) do
    print(key)
    if value.uiObj and value.uiObj:IsShown() then
      if value.cid ~= nil and not value.cid then
        standReportEvent("11", "MINI_MLMAP_INTRO_1", value.oID, "view")
      else
        standReportEvent("11", "MINI_MLMAP_INTRO_1", value.oID, "view", {cid = cid})
      end
    end
  end
end

function CloudServerDetailView:RefreshDetailUI(info, nickname)
  print("CloudServerDetailView:RefreshDetailUI", info)
  local serverid = info._k_
  local uin, _ = getRoomUinAndRoomID(serverid)
  local stri = GetS(889) .. nickname
  self.name:SetText(stri)
  self.mininumber:SetText(GetS(4714, uin))
  local gameLabel = info.label == 0 and 1 or info.label
  SetRoomTag(self.typeicon, self.typename, gameLabel)
  local ruin, rid = getRoomUinAndRoomID(serverid)
  if ruin then
    self.serverid:SetText(GetS(9511) .. ": " .. ruin .. "-" .. rid)
  else
    self.serverid:SetText(GetS(9511) .. ": " .. serverid)
  end
  if info.collect_num then
    local numberChange = info.collect_num
    if 10000 <= numberChange then
      numberChange = "9999+"
    end
    self.colloc_number:SetText(numberChange)
    if CSCollectRoom:IsCollectRoom(serverid) then
      self.colloc_number:SetTextColor(255, 216, 0)
    else
      self.colloc_number:SetTextColor(255, 255, 255)
    end
  else
    self.colloc_number:SetText(0)
    self.colloc_number:SetTextColor(255, 255, 255)
  end
  if info.lastLoginTime then
    local lastloginday = os.date("%d", info.lastLoginTime)
    local currentday = os.date("%d", getServerTime())
    if lastloginday >= currentday then
      self.lastlogin:SetText(GetS(9512) .. ": #c01C210" .. os.date("%H:%M", info.lastLoginTime))
    elseif currentday == lastloginday + 1 then
      self.lastlogin:SetText(GetS(9512) .. ": #c01C210" .. GetS(513))
    else
      self.lastlogin:SetText(GetS(9512) .. ": #c01C210" .. currentday - lastloginday .. GetS(514))
    end
  else
    self.lastlogin:SetText(GetS(9512) .. ": #c01C210" .. GetS(512))
  end
  if info.room_memo and info.room_memo ~= "" then
    local tmpMemo = GetCSRoomMemoShow(info)
    if tmpMemo == "" then
      stri = GetS(178)
    else
      stri = tmpMemo
    end
  else
    stri = GetS(178)
  end
  self.desc:SetText(stri, 224, 220, 202)
  self.picture:SetTexture(mapservice.thumbnailDefaultTexture)
  if info.thumbnail then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(info.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(info.thumbnail, thumbnail_, nil, self.picture:GetName(), function(name)
      getglobal(name):SetTexture(thumbnail_)
    end)
  end
  self:SetEnterBtnState(info)
  self:UpCollocBtnIcon(CSCollectRoom:IsCollectRoom(serverid))
  self:UpdateReportBtnAndViolationBtn(info)
end

function CloudServerDetailView:UpdateReportBtnAndViolationBtn(info)
  local key = info._k_
  local uin, _ = getRoomUinAndRoomID(key)
  local myUin = AccountManager:getUin()
  if IsCSRoomViolation(info.open_svr) then
    self.reportBtn:Hide()
    self.violationBtn:Show()
    if myUin == uin then
      if info.appeal then
        self.violationBtnTxt:SetText(GetS(9779))
      elseif getkv("cshaveChecked_" .. key) then
        self.violationBtnTxt:SetText(GetS(9778))
      else
        self.violationBtnTxt:SetText(GetS(3635))
      end
    else
      self.violationBtnTxt:SetText(GetS(3635))
    end
  else
    self.violationBtn:Hide()
    if myUin == uin then
      self.reportBtn:Hide()
      setkv("cshaveChecked_" .. key, false)
    else
      self.reportBtn:Show()
      standReportEvent("11", "MINI_MLMAP_INTRO_1", "MapReport", "view", {
        cid = self.define.Fromowid
      })
    end
  end
end

function CloudServerDetailView:ShowHeadIcon(param)
  HeadCtrl:SetPlayerHeadByUin(self.headicon:GetName(), param.uin, param.model, param.skinId)
end

function CloudServerDetailView:SetEnterBtnState(info)
  local normal_pic = self:GetChild("Normal", self.enter_btn)
  local pushed_pic = self:GetChild("PushedBG", self.enter_btn)
  if not info then
    self.enter_btn:Disable()
    normal_pic:SetGray(true)
    pushed_pic:SetGray(true)
    return
  end
  local key = info._k_
  local uin, _ = getRoomUinAndRoomID(key)
  local maintain = info.maintain or 0
  local state = info.stat or 1
  if (ns_playercenter.func.IsPlayerRentSup() or uin == AccountManager:getUin()) and IsCSRoomViolation(info.open_svr) then
    self.enter_btn:Enable()
    normal_pic:SetGray(true)
    pushed_pic:SetGray(true)
  else
    self.enter_btn:Disable()
    normal_pic:SetGray(true)
    pushed_pic:SetGray(true)
    if state == 0 then
      return
    end
    if maintain == 1 then
      if uin == AccountManager:getUin() then
        self.enter_btn:Enable()
        normal_pic:SetGray(false)
        pushed_pic:SetGray(false)
      end
    else
      self.enter_btn:Enable()
      normal_pic:SetGray(false)
      pushed_pic:SetGray(false)
    end
  end
end

function CloudServerDetailView:UpCollocBtnIcon(state)
  print("UpCollocBtnIcon", state)
  self.colloc_btn_icon:SetGray(not state)
end

function CloudServerDetailView:AddCollocNum(info)
  print(info)
  local roomInfo = info.serverinfo
  local numberChange = 0
  if roomInfo.collect_num then
    numberChange = roomInfo.collect_num + 1
    if 10000 <= numberChange then
      numberChange = "9999+"
    end
  else
    numberChange = 1
  end
  self.colloc_number:SetText(numberChange)
  self.colloc_number:SetTextColor(255, 216, 0)
  roomInfo.collect_num = numberChange
  return info
end

function CloudServerDetailView:ReduceCollocNum(info)
  local roomInfo = info.serverinfo
  local numberChange = 0
  if roomInfo.collect_num then
    numberChange = roomInfo.collect_num - 1
  else
    numberChange = 0
  end
  self.colloc_number:SetText(numberChange)
  self.colloc_number:SetTextColor(255, 255, 255)
  roomInfo.collect_num = numberChange
  return info
end

function CloudServerDetailView:Reset()
  self.reportBtn:Hide()
  self.violationBtn:Hide()
end
