local NewPlayerCenterMiniShowCtrl = Class("NewPlayerCenterMiniShowCtrl", ClassList.UIBaseCtrl)

function NewPlayerCenterMiniShowCtrl:Create(param)
  return ClassList.NewPlayerCenterMiniShowCtrl.new(param)
end

function NewPlayerCenterMiniShowCtrl:Init(param)
  self.define.tabDefines = {
    DressUp = 1,
    Custom = 2,
    Mount = 3,
    Weapon = 4
  }
  self.define.tabNameIds = {
    {
      ID = self.define.tabDefines.DressUp,
      strID = 3126
    },
    {
      ID = self.define.tabDefines.Custom,
      strID = 9250
    },
    {
      ID = self.define.tabDefines.Mount,
      strID = 215
    },
    {
      ID = self.define.tabDefines.Weapon,
      strID = 3756
    }
  }
  self.define.actorViewCfgs = {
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
    actorScale = 1.9,
    actorScale1 = 1.6,
    actorId = 5000,
    actorDefaultTexPath = "entity/player/player12/body.png"
  }
  self.define.skinListViewCfgs = {
    width = 1044,
    height = 570,
    titleHeight = 36,
    itemHeight = 235,
    mountHeight = 132,
    titleStartOffsetX = 0,
    titleStartOffsetY = 10,
    itemStartOffsetX = 0,
    itemStartOffsetY = 10,
    mountStartOffsetX = 0,
    mountStartOffsetY = 20
  }
  self.define.horselevelCount = 6
  self.define.HorseTag = {
    [1] = {
      name = GetS(30059),
      uvName = "label_shop_new"
    },
    [2] = {
      name = GetS(32511),
      uvName = "label_shop_time"
    },
    [3] = {
      name = GetS(9003),
      uvName = "label_shop_hot"
    },
    [4] = {
      name = GetS(32521),
      uvName = "label_shop_sale"
    }
  }
  self.define.HorseQua = {
    [1] = {
      name = GetS(41006),
      uvName = "label_quality_blue"
    },
    [2] = {
      name = GetS(41007),
      uvName = "label_quality_purple"
    },
    [3] = {
      name = GetS(41008),
      uvName = "label_quality_orange"
    },
    [4] = {
      name = GetS(20299),
      uvName = "label_quality_colourful"
    }
  }
  self.define.dressTipDesc = {
    descColor = {
      61,
      69,
      70
    },
    maxFeatureNum = 5,
    featureOffset = 35,
    featureHeight = 35
  }
  self.define.gifLogoPath = "ui/mobile/texture0/bigtex"
  self.define.bgDefaultPath = "ui/mobile/texture0/bigtex/dtxx_beijingtu.png"
  self.define.bgConfigPath = "ui/mobile/texture0/bigtex/%s.png"
  self.define.descBgBlendAlpha = 0.6
  self.define.customCfgs = {
    partTypes = {
      {
        index = 1,
        nameID = 9235,
        icon = "icon_custom_head.png"
      },
      {
        index = 2,
        nameID = 9236,
        icon = "icon_custom_Expression"
      },
      {
        index = 3,
        nameID = 9237,
        icon = "icon_custom_mask.png"
      },
      {
        index = 4,
        nameID = 9238,
        icon = "icon_custom_cloth.png"
      },
      {
        index = 5,
        nameID = 9278,
        icon = "icon_custom_hands.png"
      },
      {
        index = 6,
        nameID = 9239,
        icon = "icon_custom_pants.png"
      },
      {
        index = 7,
        nameID = 9240,
        icon = "icon_custom_shoes.png"
      },
      {
        index = 8,
        nameID = 9241,
        icon = "icon_custom_back.png"
      },
      {
        index = 9,
        nameID = 9279,
        icon = "icon_custom_foot.png"
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68,
    partListView = {
      width = 250,
      height = 540,
      cellCountOfRow = 2,
      startOffsetX = 15,
      offsetX = 116,
      offsetY = 10,
      cellWidth = 103,
      cellHeight = 106
    },
    part = {
      iconPath = "ui/roleicons/avatar_icon1000_%s.png",
      defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
      sortBase1 = 1000000,
      sortBase2 = 10000,
      sortBase3 = 100
    }
  }
  self.define.dayTimeBase = 86400
  self.define.shopBuyTips = 111001
  self.define.activityGetTips = 21729
  self.define.seatType = {
    none = 0,
    normal = 1,
    ar = 2
  }
  self.define.weaponSort = {
    iconPath = "ui/gunicons/%d.png",
    defaultIconPath = "ui/gunicons/weapon_default.png"
  }
  self.define.weaponCellBg = {
    "img_icon_custom",
    "img_icon_custom_zs",
    "img_icon_custom_hs",
    "img_icon_custom_cs"
  }
  self.define.weaponTag = {
    default = 0,
    limit = 1,
    special = 2,
    hot = 3
  }
  self.define.tabMaxNum = #self.define.tabNameIds
  self.define.skinRowMaxNum = 5
  self.define.mountRowMaxNum = 7
  self.define.customRowMaxNum = 3
  self.define.weaponRowMaxNum = 7
end

function NewPlayerCenterMiniShowCtrl:Start()
  self.view:RefreshTabDescs(self.define.tabNameIds)
  self:ReportStandData("-", "view")
end

function NewPlayerCenterMiniShowCtrl:Refresh()
  self:HandleAnimComplete()
  self.model:LoadRideHorseTagList()
  self:MiniShowTabBtnTemplate_OnClick(self.define.tabDefines.DressUp)
end

function NewPlayerCenterMiniShowCtrl:Reset()
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ActorAnimComplete", self.AnimCompleteCallBack)
end

function NewPlayerCenterMiniShowCtrl:MiniShowTabBtnTemplate_OnClick(id)
  if id == nil then
    local curTabID = self.model:GetCurSelectTabID()
    if curTabID == this:GetClientID() then
      return
    end
  end
  id = id or this:GetClientID()
  self.model:SetCurSelectTabID(id)
  self.view:RefreshTabViewShow(self.define.tabMaxNum, id)
  self.view:RefreshListViewShow(self.define.tabMaxNum, id)
  self:ReqPlayerProfile(id)
end

function NewPlayerCenterMiniShowCtrl:ReqPlayerProfile(id)
  local uin = self.model:GetIncomingParam().uin
  local listType = self.model:GetCurSelectTabID()
  local myUin = AccountManager:getUin()
  if uin == myUin then
    self.view:SetPermission(true, listType)
    self:ShowMiniShowData(id)
  else
    local url = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin .. "&" .. http_getS1Map()
    ShowLoadLoopFrame(true, "file:NewPlayerCenterMiniShowCtrl -- func:ReqPlayerProfile")
    
    local function callback(data)
      ShowLoadLoopFrame(false)
      local listType = self.model:GetCurSelectTabID()
      local ret = data.ret
      if ret == 0 then
        print("\232\175\183\230\177\130\231\142\169\229\174\182profile\230\136\144\229\138\159:")
        local profile = data.profile or {}
        local permission = profile.permission or {}
        local display = tonumber(permission.display or 0)
        self.model:SetPermissionData(display)
        local isfriend = IsMyFriend(uin)
        if display == 0 or display == 1 and isfriend then
          self.view:SetPermission(true, listType)
          threadpool:work(function()
            self:ShowMiniShowData(id)
          end)
        else
          self.view:SetPermission(false, listType)
          self.model:SetCurSelectTabData({})
          local listDataRow = self:GetListViewDataRow()
          self.view:SetEmptyFrameVisible(listDataRow <= 0 and true or false)
          self.view:RefreshListView(id, listDataRow)
        end
      else
        print("\232\175\183\230\177\130\231\142\169\229\174\182profile\229\164\177\232\180\165:")
        self.view:SetPermission(false, listType)
        self.model:SetCurSelectTabData({})
        local listDataRow = self:GetListViewDataRow()
        self.view:SetEmptyFrameVisible(listDataRow <= 0 and true or false)
        self.view:RefreshListView(id, listDataRow)
      end
    end
    
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function NewPlayerCenterMiniShowCtrl:ShowMiniShowData(id)
  self:ReqMiniShowData(id, function()
    local listDataRow = self:GetListViewDataRow()
    print("listDataRow", listDataRow)
    self.view:SetEmptyFrameVisible(listDataRow <= 0 and true or false)
    self.view:RefreshListView(id, listDataRow)
  end)
end

function NewPlayerCenterMiniShowCtrl:GetListViewDataRow()
  return #self.model:GetCurSelectTabData()
end

function NewPlayerCenterMiniShowCtrl:TableCellAtIndex(tableView, idx)
  local listData = self.model:GetCurSelectTabData()
  local listType = self.model:GetCurSelectTabID()
  if #listData == 0 then
    return nil
  end
  local tempIdx = idx + 1
  local bTitle = type(listData[tempIdx]) ~= "table"
  local templateName = "NewPlayerCenterMiniShowSkinGroupItemTemplate"
  if listType == self.define.tabDefines.DressUp then
    if bTitle then
      templateName = "NewPlayerCenterMiniShowSkinGroupTitleTemplate"
    end
  elseif listType == self.define.tabDefines.Custom then
  elseif listType == self.define.tabDefines.Mount then
    templateName = "NewPlayerCenterMiniShowMountGroupItemTemplate"
  elseif listType == self.define.tabDefines.Weapon then
    templateName = "NewPlayerCenterMiniShowWeaponGroupItemTemplate"
  end
  local cell, index = tableView:dequeueCell(0, templateName)
  if not cell then
    local parentName = tableView:GetName()
    local cell_name = parentName .. "Cell" .. tostring(index)
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, templateName, parentName)
  end
  cell:Show()
  if listType == self.define.tabDefines.DressUp then
    if bTitle then
      self.view:UpdateSkinGroupTitle(cell, listData[tempIdx])
    else
      self.view:UpdateSkinGroupItem(cell, listData[tempIdx], tempIdx, false)
    end
  elseif listType == self.define.tabDefines.Custom then
    self.view:UpdateSkinGroupItem(cell, listData[tempIdx], tempIdx, true, self.model:GetIncomingParam().uin)
  elseif listType == self.define.tabDefines.Mount then
    self.view:UpdateMountGroupItem(cell, listData[tempIdx], self.model:GetRideHorseTagList())
  elseif listType == self.define.tabDefines.Weapon then
    self.view:UpdateWeaponGroupItem(cell, listData[tempIdx], tempIdx, false)
  end
  return cell
end

function NewPlayerCenterMiniShowCtrl:NumberOfCellsInTableView(tableView)
  return self:GetListViewDataRow()
end

function NewPlayerCenterMiniShowCtrl:TableCellSizeForIndex(tableView, idx)
  local listData = self.model:GetCurSelectTabData()
  local def = self.define.skinListViewCfgs
  local index = idx + 1
  local listType = self.model:GetCurSelectTabID()
  if listType == self.define.tabDefines.DressUp then
    if type(listData[index]) ~= "table" then
      return def.titleStartOffsetX, def.titleStartOffsetY, def.width, def.titleHeight
    end
  elseif listType == self.define.tabDefines.Custom then
  elseif listType == self.define.tabDefines.Mount then
    return def.mountStartOffsetX, def.mountStartOffsetY, def.width, def.mountHeight
  elseif listType == self.define.tabDefines.Weapon then
    return def.mountStartOffsetX, def.mountStartOffsetY, def.width, def.mountHeight
  end
  return def.itemStartOffsetX, def.itemStartOffsetY, def.width, def.itemHeight
end

function NewPlayerCenterMiniShowCtrl:GetCustomListViewDataRow()
  return #self.model:GetCurCustomShowData()
end

function NewPlayerCenterMiniShowCtrl:SkinBtnClicked()
  local id = this:GetClientID()
  print("SkinBtnClicked id", id)
  local listType = self.model:GetCurSelectTabID()
  local data = self.model:FindData(listType, id)
  self.model:SetCurSelectID(id)
  if listType == self.define.tabDefines.DressUp then
    self.view:SetDressTipFrameVisible(true)
    self.view:SetDressActorView(data)
    self.view:SetDressSkinDesc(data)
    self.view:SetDressRightViewShopBuyVisible(not self.model:CheckOwedDreess(data.ID))
  elseif listType == self.define.tabDefines.Custom then
    self.model:SetCurCustomShowData(data)
    self.view:SetCustomTipFrameVisible(true)
    self.view:SetCustomActorView(data, self.model:GetIncomingParam().uin)
    self.view:RefreshCustomListView(self:GetCustomListViewDataRow())
  end
  local uin = self.model:GetIncomingParam().uin
  local myUin = AccountManager:getUin()
  if uin == myUin then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "-", "view", {standby2 = 6})
  else
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "-", "view", {standby2 = 7})
  end
end

function NewPlayerCenterMiniShowCtrl:HorsesBtn_Clicked()
  local horseId = this:GetClientUserData(0)
  local level = this:GetClientUserData(1)
  self.model:SetCurSelectID(horseId)
  self.view:SetHorseTipFrameVisible(true)
  local preId, preLv = self.model:GetPreHorseIdAndLev()
  self.view:DetachUIModelView(preId, preLv)
  self.view:UpdateRideLeftUI(horseId, level)
  self.view:UpdateRideTipFrameShowState(horseId, level)
  self.model:SetPreHorseIdAndLev(horseId, level)
  self.view:SetHorseRightViewShopBuy(not self.model:CheckOwedHorse(horseId, level))
end

function NewPlayerCenterMiniShowCtrl:HorseTipFrame_OnHide()
  local preId, preLv = self.model:GetPreHorseIdAndLev()
  self.view:DetachUIModelView(preId, preLv)
end

function NewPlayerCenterMiniShowCtrl:OwnerWeaponBtn_Clicked()
  local id = this:GetClientID()
  print("OwnerWeaponBtn_Clicked id", id)
  local listType = self.model:GetCurSelectTabID()
  local weaponDef = self.model:GetPreWeaponDef(id)
  local showType = 1
  if self.model:CheckOwnedWeapon(id) then
    showType = 2
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef, showType = showType})
  standReportEvent("22", "SHOP_GUN_NEW", "DetailButton", "click")
end

function NewPlayerCenterMiniShowCtrl:GetRoleView()
  local listType = self.model:GetCurSelectTabID()
  if listType == self.define.tabDefines.DressUp then
    return self.view:GetTipDressRoleView()
  elseif listType == self.define.tabDefines.Custom then
    return self.view:GetTipCustomRoleView()
  elseif listType == self.define.tabDefines.Mount then
    return self.view:GetTipHorseRoleView()
  elseif listType == self.define.tabDefines.Weapon then
    return self.view:GetTipWeaponRoleView()
  end
end

function NewPlayerCenterMiniShowCtrl:RotateBtn_MouseDown()
  local roleView = self:GetRoleView()
  if roleView then
    local rotateAngle = roleView:getRotateAngle()
    self.model:SetCurTipRoleViewRotate(rotateAngle)
  end
end

function NewPlayerCenterMiniShowCtrl:RotateBtn_MouseMove()
  if self.view:isPlayingEnterAnim() then
    return
  end
  local roleView = self:GetRoleView()
  if not roleView then
    return
  end
  local posX = roleView:getActorPosX()
  local posY = roleView:getActorPosY()
  local rotateAngle = self.model:GetCurTipRoleViewRotate()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + rotateAngle
    roleView:setRotateAngle(angle)
    self.model:SetCurTipRoleViewRotate(angle)
  end
end

function NewPlayerCenterMiniShowCtrl:UpdatePartCell(tableView, idx)
  local listData = self.model:GetCurCustomShowData()
  if #listData == 0 then
    return nil
  end
  local tempIdx = idx + 1
  local cell, index = tableView:dequeueCell(0)
  if not cell then
    local parentName = tableView:GetName()
    local cell_name = parentName .. "Cell" .. tostring(index)
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "NewPlayerCenterMiniShowCustomGroupTemplate", parentName)
  end
  cell:Show()
  self.view:UpdateCustomGroupItem(cell, listData[tempIdx])
  return cell
end

function NewPlayerCenterMiniShowCtrl:GetPartCellCount()
  return self:GetCustomListViewDataRow()
end

function NewPlayerCenterMiniShowCtrl:GetPartCellSize(idx)
  return 0, 30, 432, 138
end

function NewPlayerCenterMiniShowCtrl:ReqMiniShowData(tab, callback)
  local code, ret
  local uin = self.model:GetIncomingParam().uin or 0
  self.model:SetCurSelectTabData({})
  local parseData = {}
  ShowLoadLoopFrame2(true, "file:NewPlayerCenterMiniShowCtrl -- func:ReqMiniShowData")
  if tab == self.define.tabDefines.DressUp then
    code, ret = AccountManager:getAccountData():other_query_skin_all(uin)
    ShowLoadLoopFrame2(false)
    if code == ErrorCode.OK and type(ret) == "table" then
      parseData = self.model:ParseDressData(ret)
    end
  elseif tab == self.define.tabDefines.Custom then
    code, ret = AccountManager:getAccountData():other_query_avatar_all(uin)
    ShowLoadLoopFrame2(false)
    if code == ErrorCode.OK and type(ret) == "table" then
      parseData = self.model:ParseCustomData(ret, true)
    end
  elseif tab == self.define.tabDefines.Mount then
    code, ret = AccountManager:getAccountData():other_query_rider_all(uin)
    ShowLoadLoopFrame2(false)
    if code == ErrorCode.OK and type(ret) == "table" then
      parseData = self.model:ParseHorseData(ret)
    end
  elseif tab == self.define.tabDefines.Weapon then
    self:other_query_weapon_all(uin, callback)
    return
  end
  self.model:SetCurSelectTabData(parseData)
  print("ReqMiniShowData code", code)
  print("ReqMiniShowData ret", ret)
  print("ReqMiniShowData parseData", parseData)
  if callback then
    callback()
  end
end

function NewPlayerCenterMiniShowCtrl:other_query_weapon_all(uin, callback)
  if not if_show_weapon() then
    ShowLoadLoopFrame2(false)
    return
  end
  local url = g_http_root .. "/miniw/mall?"
  local reqParams = {
    act = "query_usr_weponskin",
    id = uin
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  
  local function reqCallBack(ret)
    ShowLoadLoopFrame2(false)
    local parseData = {}
    if ret and ret.ret and ret.ret == 0 and ret.data then
      local owneWeaponSkinData = ret.data.package or {}
      local userWeaponSkinData = ret.data.wear or {}
      print("merci query_usr_weponskin ", ret.data.wear, ret.data.package)
      parseData = self.model:ParseWeaponData(ret)
    end
    self.model:SetCurSelectTabData(parseData)
    if callback then
      callback()
    end
  end
  
  ns_http.func.rpc(url, reqCallBack, nil, nil, true, true)
end

function NewPlayerCenterMiniShowCtrl:MiniShowBuy_Clicked()
  local listType = this:GetClientID()
  local id = self.model:GetCurSelectID()
  if not GetInst("UIManager"):GetCtrl("Shop") then
    local _entryType
    if getglobal("PlayMainFrame") and getglobal("PlayMainFrame"):IsShown() then
      print("\230\184\184\230\136\143\229\134\133\230\137\147\229\188\128\229\149\134\229\159\142\229\133\179\233\151\173\230\151\182\228\184\141\232\166\129\230\137\147\229\188\128\233\166\150\233\161\181")
      _entryType = 100
    end
    MiniLobbyFrameBottomShop_OnClick(_entryType)
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  if listType == self.define.tabDefines.DressUp then
    local data = self.model:FindData(listType, id)
    if data then
      local frameLevels = {
        {
          node = getglobal("NewPlayerCenterMiniShowDressTipFrame"),
          level = getglobal("NewPlayerCenterMiniShowDressTipFrame"):GetFrameLevel()
        },
        {
          node = getglobal("PlayerExhibitionCenter"),
          level = getglobal("PlayerExhibitionCenter"):GetFrameLevel()
        },
        {
          node = getglobal("RoomFrame"),
          level = getglobal("RoomFrame"):GetFrameLevel()
        },
        {
          node = getglobal("NewPlayerCenterMiniShow"),
          level = getglobal("NewPlayerCenterMiniShow"):GetFrameLevel()
        }
      }
      for i, v in ipairs(frameLevels) do
        v.node:SetFrameLevel(1006)
      end
      ShopJumpTabView(shoptabDta.skinLib, 6)
      GetInst("UIManager"):Open("ShopSkinDisplay", {
        skinId = data.ID,
        tabType = 2
      })
      self.view:SetDressTipFrameVisible(false)
      GetInst("UIManager"):GetCtrl("Shop"):SetShopResetCall(function()
        for i, v in ipairs(frameLevels) do
          v.node:SetFrameLevel(v.level)
        end
      end)
    end
  elseif listType == self.define.tabDefines.Mount then
    ShopJumpTabView(shoptabDta.mounts, 6)
    GetInst("UIManager"):GetCtrl("ShopMounts"):SelectRide(id, nil, true)
    self.view:SetHorseTipFrameVisible(false)
  elseif listType == self.define.tabDefines.Weapon then
  end
end

function NewPlayerCenterMiniShowCtrl:ReportStandData(oID, evCode, evTb)
  standReportEvent("7", "MINI_SHOW_POPUP", oID, evCode, evTb)
end

function NewPlayerCenterMiniShowCtrl:OnHide()
  self.view:DetachAllActor()
end

function NewPlayerCenterMiniShowCtrl:HandleAnimComplete()
  SandboxLua.eventDispatcher:CreateEvent(nil, "ActorAnimComplete")
  self.AnimCompleteCallBack = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ActorAnimComplete", function(context)
    local param = context:GetParamData()
    print("merci NewPlayerCenterMiniShowCtrl param ", param)
    if not param then
      return
    end
    self.view:setPlayingEnterAnim(false)
  end)
end
