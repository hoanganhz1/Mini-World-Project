local activity_rewardCtrl = Class("activity_rewardCtrl", ClassList.UIBaseCtrl)

function SignInSwitchAccount()
  ActivityMainCtrl:AntiActive()
end

function activity_rewardCtrl:Create(param)
  return ClassList.activity_rewardCtrl.new(param)
end

function activity_rewardCtrl:Init(param)
end

function activity_rewardCtrl:Start()
  self.super:Start()
  print("activity_rewardCtrl:Start")
  local param = self.model:GetIncomingParam()
  local standby = 0
  if param and param.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Reward", "view", {standby1 = standby})
  self:RefreshView()
  self.view.widgets.langCtrl:setSelectedIndex(get_game_lang())
end

function activity_rewardCtrl:Refresh()
  self.super:Refresh()
  print("activity_rewardCtrl:Refresh")
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(4)
  self.view.root:setOpaque(false)
end

function activity_rewardCtrl:RefreshView()
  local param = self.model:GetIncomingParam()
  print(" activity_rewardCtrl:RefreshView ", param)
  if param and param.msg and param.msg.signRecord then
    print(" activity_rewardCtrl:RefreshView ", param.msg)
    print(" activity_rewardCtrl:RefreshView ", param.msg.award_list)
    local signIndex = activity_home_patService:GetSignIndex()
    local saveSignInList = activity_home_patDataMgr:GetSignInList()
    print("get saveSignInList", saveSignInList[signIndex])
    print("get index", signIndex)
    local id = saveSignInList[signIndex].showId
    local num = saveSignInList[signIndex].showNum
    if signIndex == 7 then
      for i, v in ipairs(saveSignInList[signIndex]) do
        if tonumber(v.id) == tonumber(param.msg.signRecord[signIndex]) then
          id = v.id
          num = v.num
        end
      end
    end
    local tex = MiniuiGetItemIconTexture(id)
    self.view.widgets.iconloader:setTexture(tex)
    print("minibean id is ", id)
    local itemdef = ItemDefCsv:get(id)
    print("itemdef.Name is ", itemdef.Name)
    if itemdef then
      local needAddEnd = get_game_lang() == gb_enumLang.LANGUAGE_PTB
      needAddEnd = needAddEnd and 1 < num
      if needAddEnd then
        self.view.widgets.awardTxt:setText(tostring(num) .. " " .. itemdef.Name .. "s")
      elseif get_game_lang() == gb_enumLang.LANGUAGE_EN then
        self.view.widgets.awardTxt:setText(itemdef.Name .. " * " .. tostring(num) .. " ")
      else
        self.view.widgets.awardTxt:setText(tostring(num) .. itemdef.Name)
      end
    end
  end
  MiniLog(" activity_rewardCtrl:RefreshView 1")
  self.model:checkFunc(function()
    self:RefreshList()
  end)
end

function activity_rewardCtrl:RefreshList()
  local param = self.model:GetIncomingParam()
  if activity_home_patDataMgr:GetMapRecommendConf() then
    self.maps = {}
    self.model:AddDefaultMap(self.maps)
  else
    self.maps = activity_home_patDataMgr:GetMaps() or {}
    if #self.maps < 3 then
      self.model:AddDefaultMap(self.maps)
    end
  end
  local mapIds = self.maps
  
  local function func(maps, userdata)
    self.view.widgets.centerList:setNumItems(#maps)
    for i = 1, #maps do
      local itemObj = self.view.widgets.centerList:getChildAt(i - 1)
      GetInst("MiniUIEventDispatcher"):addEventListener(itemObj, UIEventType_Click, function(obj, context)
        local standby = 0
        if param and param.showInActivityFrame then
          standby = 1
        end
        standReportEvent("2106", "SIGNIN", "Rewardmap", "click", {standby1 = standby, standby2 = i})
        self:standbyReportMapClick()
        self:SetMapActiveInfo(mapIds[i])
        local mapIdTable = {}
        mapIdTable.mapId = mapIds[i]
        mapIdTable.createRoomType = launchGameCreateRoomType.autoCreate
        mapIdTable.type = launchGameEnterType.quickEnter
        JsBridge:launchGame(mapIdTable)
        GetInst("MiniUIManager"):CloseUI("activity_rewardAutoGen")
        GetInst("MiniUIManager"):CloseUI("activity_home_patAutoGen")
        getglobal("MItemTipsFrame"):Hide()
        ActivityMainCtrl:AntiActive()
        local miniUIManager = GetInst("MiniUIManager")
        miniUIManager:CloseUI("activityCenterMainPageAutoGen")
      end)
    end
    self:refreshAllMap(maps)
  end
  
  ReqMapInfo(mapIds, func)
end

function activity_rewardCtrl:refreshAllMap(maps)
  for i = 1, #maps do
    if 3 < i then
      return
    end
    local map = maps[i]
    local itemObj = self.view.widgets.centerList:getChildAt(i - 1)
    local nameTxt = itemObj:getChild("n2")
    local icon = itemObj:getChild("icon")
    local gameLabel = tonumber(map.label) or 0
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(map.worldtype or 0)
    end
    self:SetRoomTag(nil, nameTxt, gameLabel)
    local url_list = {}
    for i = 1, #mapservice.thumbnailServers do
      local server_url = mapservice.thumbnailServers[i]
      local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
      table.insert(url_list, url)
    end
    local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
    print("cache_file_path is ", cache_file_path)
    local check_md5 = map.download_thumb_md5
    DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, nil, function(errCode, file_path)
      if not tolua.isnull(icon) then
        icon:setIcon(file_path)
      end
    end)
  end
end

function activity_rewardCtrl:SetRoomTag(icon, font, index, iconcheck)
  local TypeInfo = {
    {
      nameId = 427,
      uvname = "icon_adv_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_adv_mini_d.png"
    },
    {
      nameId = 418,
      uvname = "icon_adv_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_adv_mini_d.png"
    },
    {
      nameId = 419,
      uvname = "icon_create_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_create_mini_d.png"
    },
    {
      nameId = 420,
      uvname = "icon_battle_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_battle_mini_d.png"
    },
    {
      nameId = 421,
      uvname = "icon_elec_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_elec_mini_d.png"
    },
    {
      nameId = 422,
      uvname = "icon_puzzle_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_puzzle_mini_d.png"
    },
    {
      nameId = 423,
      uvname = "icon_run_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_run_mini_d.png"
    },
    {
      nameId = 3027,
      uvname = "icon_other_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_other_mini_d.png"
    },
    {
      nameId = 7570,
      uvname = "icon_video_mini.png",
      w = 24,
      h = 24,
      checkuv = "icon_video_mini_d.png"
    }
  }
  index = tonumber(index)
  if index == nil then
    return
  end
  if index <= 0 or index > #TypeInfo then
    if 100 < index then
      index = index - 100
      if index > #TypeInfo then
        return
      end
    else
      return
    end
  end
  if icon and HasUIFrame(icon:GetName()) then
    icon:SetTexUV(TypeInfo[index].uvname)
    icon:SetSize(TypeInfo[index].w, TypeInfo[index].h)
  end
  if font and font.setText then
    font:setText(GetS(TypeInfo[index].nameId))
  end
  if iconcheck and iconcheck.SetTexUV and iconcheck.SetSize then
    iconcheck:SetTexUV(TypeInfo[index].checkuv)
    iconcheck:SetSize(TypeInfo[index].w, TypeInfo[index].h)
  end
end

function activity_rewardCtrl:Reset()
  self.super:Reset()
end

function activity_rewardCtrl:FGUIHandleEvent(eventName)
end

function activity_rewardCtrl:closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_rewardAutoGen")
end

function activity_rewardCtrl:centerListClickItem(obj, context)
end

function activity_rewardCtrl:standbyReportMapClick()
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local reportInfo = {act_id = 1}
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "SmallMapCard", "click", reportInfo)
end

function activity_rewardCtrl:SetMapActiveInfo(mapId)
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local reportInfo = {act_id = 1, cid = mapId}
  setReportParamsCache(21, "NEW_ACTIVITY_CENTER_DAILY_ACT", "SmallMapCard", "", reportInfo)
end
