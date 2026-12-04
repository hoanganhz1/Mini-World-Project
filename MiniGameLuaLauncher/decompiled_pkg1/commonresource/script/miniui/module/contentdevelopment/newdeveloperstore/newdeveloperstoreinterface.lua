local NewDeveloperStoreInterface = Class("NewDeveloperStoreInterface")
local instance

function NewDeveloperStoreInterface:GetInst()
  if instance == nil then
    instance = ClassList.NewDeveloperStoreInterface.instance()
  end
  return instance
end

function NewDeveloperStoreInterface:Init()
  self:CreatEvent()
  self.VipOne = false
  self.VipThree = false
  self.RunFileName = {
    "VIPCommentComment",
    "WelfareFromComment",
    "SkinMain"
  }
  self.RunFromName = {
    "VIPComment",
    "WelfareFrom",
    "SkinMain"
  }
  self.EditFileName = {
    "VipFromComment",
    "WelfareFromComment",
    "SkinMain"
  }
  self.EditFromName = {
    "VipFrom",
    "WelfareFrom",
    "SkinMain"
  }
  self.StoreType = -1
  self.VipSetChange = false
  self.VipUpSateChange = false
  self.WelfareSetChange = false
  self.WelfareUpSateChange = false
  self.AdSetChange = false
  self.AdUpSateChange = false
  self.CurrentFrom = 1
  self.pageInfo = {}
  self.islocalData = true
  self.fristReqRedpoint = false
  self.ctypeTbl = {
    ct_login_hour = 1,
    ct_login_day = 2,
    ct_login_week = 3,
    ct_login_month = 4,
    ct_evaluate_map = 5,
    ct_comment = 6,
    ct_collect_map = 7,
    ct_consume_money = 8,
    ct_consume_minibean = 9,
    ct_consume_minidian = 10,
    ct_new_player_welfare = 11
  }
end

function NewDeveloperStoreInterface:GetWelfareCtypeTbl()
  return self.ctypeTbl
end

function NewDeveloperStoreInterface:CreatEvent()
  SandboxLua.eventDispatcher:CreateEvent(nil, "VIPSET_CHANGE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "DEV_NUMRESH")
  SandboxLua.eventDispatcher:CreateEvent(nil, "WELFARE_CHANGE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "DEVELOPERICO_SELECT")
end

function NewDeveloperStoreInterface:InGame()
  self.VipOne = false
  self.VipThree = false
  self.VipInfo = {}
  self.owid = 0
  self.Upload = false
  self.StoreType = -1
  self.VipSetChange = false
  self.VipUpSateChange = false
  self.WelfareSetChange = false
  self.WelfareUpSateChange = false
  self.AdSetChange = false
  self.AdUpSateChange = false
  self.islocalData = true
  if not self.vipsetchangeCall then
    self.vipsetchangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "VIPSET_CHANGE", function(context)
      local paramData = context:GetParamData()
      local strdata = paramData.data
      local ret, data = pcall(JSON.decode, JSON, strdata)
      if ret and data then
        if data.changetype == 4 then
          self.VipUpSateChange = true
        else
          self.VipSetChange = true
        end
      end
      DeveloperStoreDealSubmintButtonShow()
    end)
  end
  if not self.welfarechangeCall then
    self.welfarechangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "WELFARE_CHANGE", function(context)
      local paramData = context:GetParamData()
      local strdata = paramData.data
      local ret, data = pcall(JSON.decode, JSON, strdata)
      if ret then
        if data.changetype == 7 then
          self.AdUpSateChange = true
        elseif data.changetype == 8 then
          self.WelfareUpSateChange = true
        elseif data.changetype <= 3 then
          self.AdSetChange = true
        elseif data.changetype >= 4 and data.changetype < 7 then
          self.WelfareSetChange = true
        end
      end
    end)
  end
  if not self.devnunreshCall then
    self.devnunreshCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "DEV_NUMRESH", function(context)
      local paramData = context:GetParamData()
      local fromtype = paramData.fromtype
      self:ReshNum(fromtype)
      if self:FromIsShow() and (self.AdSetChange or self.WelfareSetChange) then
        DeveloperStoreDealSubmintButtonShow()
      end
    end)
  end
  self:ReqDeveloperStoreBtnRedPoint()
  self.AdInfo = {}
  self.AdInfo.Adinfo = {}
  self.WelfareInfo = {}
  self.WelfareInfo.Welfareinfo = {}
end

function NewDeveloperStoreInterface:LeveaGame()
  if self.vipsetchangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "VIPSET_CHANGETOMANAGE", self.vipsetchangeCall)
    self.vipsetchangeCall = nil
  end
  if self.welfarechangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "WELFARE_CHANGE", self.welfarechangeCall)
    self.welfarechangeCall = nil
  end
  if self.devnunreshCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "DEV_NUMRESH", self.devnunreshCall)
    self.devnunreshCall = nil
  end
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
    self.initlikeStateCall = nil
  end
  self:SetFristReqDeveloperStoreRedPoint(false)
end

function NewDeveloperStoreInterface:VipInfoIsNull()
  if self.VipInfo and self.VipInfo.Vipinfo and next(self.VipInfo.Vipinfo) ~= nil then
    return false
  end
  return true
end

function NewDeveloperStoreInterface:AdAndWelfareIsNull()
  if self.AdInfo and self.AdInfo.Adinfo and next(self.AdInfo.Adinfo) ~= nil or self.WelfareInfo and self.WelfareInfo.Welfareinfo and next(self.WelfareInfo.Welfareinfo) ~= nil then
    return false
  end
  return true
end

function NewDeveloperStoreInterface:InitInfo(callFun)
  if self.owid == 0 then
    self.owid = G_GetFromMapid()
    self.Upload = self:MapIsUpload(self.owid)
  end
  self.mapid, self.authoruin = self:GetMapidAndUin()
  if self.Upload then
    self.islocalData = false
    self:InitRemoteVipInfo(function()
      self:InitRemoteAdInfo(function()
        self:InitRemoteWelfareInfo(function()
          if callFun then
            callFun()
          end
        end)
      end)
    end)
  else
    self.islocalData = true
    self.VipInfo = self.VipInfo or {}
    self.VipInfo.Vipinfo = {}
    self.AdInfo = self.AdInfo or {}
    self.AdInfo.Adinfo = {}
    self.WelfareInfo = self.WelfareInfo or {}
    self.WelfareInfo.Welfareinfo = {}
    local path = self:GetMapInfoStoreVipInfoFilePath(self.mapid)
    if path and gFunc_isFileExist(path) then
      local readtype, data = self:StoreFileRead(self.mapid)
      if readtype then
        for k, v in pairs(data) do
          if k == "Vipinfo" then
            self.VipInfo.Vipinfo = v
          elseif k == "Adinfo" then
            self.AdInfo.Adinfo = v
          elseif k == "Welfareinfo" then
            self.WelfareInfo.Welfareinfo = v
          end
        end
      end
    end
    if callFun then
      callFun()
    end
  end
end

function NewDeveloperStoreInterface:InitRemoteVipInfo(callFun)
  if isAbroadEvn() then
    self.VipInfo = {}
    self.VipInfo.Vipinfo = {}
    if callFun then
      callFun()
    end
  else
    GetInst("NewDeveloperStoreServer"):GetVipInfo(self.authoruin, self.mapid, function(code, msg, data)
      if code ~= 0 then
        self.VipInfo = {}
        self.VipInfo.Vipinfo = {}
      elseif next(data) ~= nil then
        self.VipInfo.Vipinfo = {}
        self.VipInfo.Vipinfo.desc = data.txt
        self.VipInfo.Vipinfo.info = data.config
        self.VipInfo.Vipinfo.state = data.state
        self.VipInfo.Vipinfo.updown = data.open
      else
        self.VipInfo = {}
        self.VipInfo.Vipinfo = {}
      end
      if callFun then
        callFun()
      end
    end)
  end
end

function NewDeveloperStoreInterface:InitRemoteAdInfo(callFun)
  if isAbroadEvn() then
    self.AdInfo = {}
    self.AdInfo.Adinfo = {}
    if callFun then
      callFun()
    end
  else
    GetInst("NewDeveloperStoreServer"):GetWelfareInfo(self.mapid, 3, self.authoruin, function(code, msg, data)
      if code ~= 0 then
        self.AdInfo = {}
        self.AdInfo.Adinfo = {}
      elseif next(data) ~= nil then
        self.AdInfo.Adinfo = {}
        if data.config then
          local ret, tdata = pcall(JSON.encode, JSON, data.config)
          if ret and tdata then
            self.AdInfo.Adinfo.config = tdata
          end
        end
        if data.tickets then
          self.AdInfo.Adinfo.tickets = data.tickets
        else
          self.AdInfo.Adinfo.tickets = 0
        end
        if data.ad_views then
          self.AdInfo.Adinfo.ad_views = data.ad_views
        else
          self.AdInfo.Adinfo.ad_views = 0
        end
      else
        self.AdInfo = {}
        self.AdInfo.Adinfo = {}
      end
      if callFun then
        callFun()
      end
    end)
  end
end

function NewDeveloperStoreInterface:InitRemoteWelfareInfo(callFun)
  if isAbroadEvn() then
    self.WelfareInfo = {}
    self.WelfareInfo.Welfareinfo = {}
    if callFun then
      callFun()
    end
  else
    GetInst("NewDeveloperStoreServer"):GetWelfareInfo(self.mapid, 2, self.authoruin, function(code, msg, data)
      if code ~= 0 then
        self.WelfareInfo = {}
        self.WelfareInfo.Welfareinfo = {}
      elseif next(data) ~= nil then
        self.WelfareInfo.Welfareinfo = {}
        if data.config then
          local ret, tdata = pcall(JSON.encode, JSON, data.config)
          if ret and tdata then
            self.WelfareInfo.Welfareinfo.config = tdata
          end
        end
        if data.ids then
          self.WelfareInfo.Welfareinfo.ids = data.ids
        else
          self.WelfareInfo.Welfareinfo.ids = {}
        end
      else
        self.WelfareInfo = {}
        self.WelfareInfo.Welfareinfo = {}
      end
      if callFun then
        callFun()
      end
    end)
  end
end

function NewDeveloperStoreInterface:FlushRemoteWelfareInfo(callFun)
  GetInst("NewDeveloperStoreServer"):GetWelfareInfo(self.mapid, 2, self.authoruin, function(code, msg, data)
    if code ~= 0 then
    elseif next(data) ~= nil then
      self.WelfareInfo.Welfareinfo = {}
      if data.config then
        local ret, tdata = pcall(JSON.encode, JSON, data.config)
        if ret and tdata then
          self.WelfareInfo.Welfareinfo.config = tdata
        end
      end
      if data.ids then
        self.WelfareInfo.Welfareinfo.ids = data.ids
      else
        self.WelfareInfo.Welfareinfo.ids = {}
      end
    end
    if callFun then
      callFun()
    end
  end)
end

function NewDeveloperStoreInterface:ReadUpload(lowid, lmapid)
  local uin_ = AccountManager:getUin()
  local revipinfo = {}
  local reAdinfo = {}
  local reWelfareinfo = {}
  GetInst("NewDeveloperStoreServer"):GetVipInfo(uin_, lmapid, function(code, msg, data)
    if data and next(data) ~= nil then
      revipinfo.desc = data.txt
      revipinfo.info = data.config
      revipinfo.state = data.state
      revipinfo.updown = data.open
    end
    GetInst("NewDeveloperStoreServer"):GetWelfareInfo(lmapid, 3, uin_, function(code1, msg1, data1)
      if data1 and next(data1) ~= nil then
        if data1.config then
          local ret, strdata = pcall(JSON.encode, JSON, data1.config)
          if ret and strdata then
            reAdinfo.config = strdata
          end
        end
        if data1.tickets then
          reAdinfo.tickets = data1.tickets
        else
          reAdinfo.tickets = 0
        end
      end
      GetInst("NewDeveloperStoreServer"):GetWelfareInfo(lmapid, 2, uin_, function(code2, msg2, data2)
        if data2 then
          if next(data2) ~= nil then
            if data2.config then
              local ret, strdata2 = pcall(JSON.encode, JSON, data2.config)
              if ret and data1 then
                reWelfareinfo.config = strdata2
              end
            end
            if data2.ids then
              reWelfareinfo.ids = data2.ids
            else
              reWelfareinfo.ids = {}
            end
          end
          self:UploadSeting(lmapid, revipinfo, reAdinfo, reWelfareinfo)
        end
      end)
    end)
  end)
end

function NewDeveloperStoreInterface:UploadSeting(wid, vip, ad, welfare)
  local path = self:GetMapInfoStoreVipInfoFilePath(wid)
  if path and gFunc_isFileExist(path) then
    local readtype, data = self:StoreFileRead(wid)
    if readtype then
      local vipinfo = {}
      local welfareinfo = {}
      local adinfo = {}
      for k, v in pairs(data) do
        if k == "Vipinfo" then
          vipinfo = v
        elseif k == "Adinfo" then
          adinfo = v
        elseif k == "Welfareinfo" then
          welfareinfo = v
        end
      end
      local param = {}
      if not vip.state then
        param.Vipinfo = vipinfo
        self:SaveRemoteVipInfoData(wid, param, function(code)
        end)
      end
      if next(ad) == nil then
        local param1 = {}
        param1.Adinfo = adinfo
        self:SaveRemoteAdInfoData(wid, param1, function(code1)
        end)
      end
      if next(welfare) == nil then
        local param2 = {}
        param2.Welfareinfo = welfareinfo
        self:SaveRemoteWelfareInfoData(wid, param2, function(code2)
        end)
      end
    end
  end
end

function NewDeveloperStoreInterface:SaveVipInfo(callfun)
  if self.Upload then
    if self.VipSetChange then
      self:SaveRemoteVipInfoData(self.mapid, self.VipInfo, callfun)
    elseif callfun then
      callfun(5)
    end
    self.VipUpSateChange = false
    self.VipSetChange = false
  elseif self.VipSetChange or self.VipUpSateChange then
    self:SaveLocalVipInfoData(callfun)
    self.VipUpSateChange = false
    self.VipSetChange = false
  elseif callfun then
    callfun(5)
  end
end

function NewDeveloperStoreInterface:SaveInfo(callfun)
  if self.Upload then
    local seting = false
    if self.VipSetChange then
      self:SaveRemoteVipInfoData(self.mapid, self.VipInfo, function(code)
        local seting2 = false
        if self.AdSetChange then
          self:SaveRemoteAdInfoData(self.mapid, self.AdInfo, function(code2)
            if self.WelfareSetChange then
              self:SaveRemoteWelfareInfoData(self.mapid, self.WelfareInfo, function(code3)
                callfun(code3)
              end)
              self.WelfareSetChange = false
              self.WelfareUpSateChange = false
            else
              callfun(code2)
            end
          end)
          seting2 = true
          self.AdSetChange = false
          self.AdUpSateChange = false
        end
        if not seting2 and self.WelfareSetChange then
          self:SaveRemoteWelfareInfoData(self.mapid, self.WelfareInfo, function(code3)
            callfun(code3)
          end)
          seting2 = true
          self.WelfareSetChange = false
          self.WelfareUpSateChange = false
        end
        if not seting2 then
          callfun(code)
        end
      end)
      self.VipUpSateChange = false
      self.VipSetChange = false
      seting = true
    end
    if not seting and self.AdSetChange then
      self:SaveRemoteAdInfoData(self.mapid, self.AdInfo, function(code2)
        local seting3 = false
        if self.WelfareSetChange then
          self:SaveRemoteWelfareInfoData(self.mapid, self.WelfareInfo, function(code3)
            callfun(code3)
          end)
          seting3 = true
          self.WelfareSetChange = false
          self.WelfareUpSateChange = false
        end
        if not seting3 then
          callfun(code2)
        end
      end)
      seting = true
      self.AdSetChange = false
      self.AdUpSateChange = false
    end
    if not seting and self.WelfareSetChange then
      self:SaveRemoteWelfareInfoData(self.mapid, self.WelfareInfo, function(code3)
        callfun(code3)
      end)
      seting = true
      self.WelfareSetChange = false
      self.WelfareUpSateChange = false
    end
    if not seting and callfun then
      callfun(5)
    end
  elseif self.VipSetChange or self.VipUpSateChange or self.WelfareSetChange or self.WelfareUpSateChange or self.AdSetChange or self.AdUpSateChange then
    self.VipUpSateChange = false
    self.VipSetChange = false
    self.WelfareSetChange = false
    self.WelfareUpSateChange = false
    self.AdSetChange = false
    self.AdUpSateChange = false
    self:SaveLocalInfoData(callfun)
  elseif callfun then
    callfun(5)
  end
  GetInst("NewDeveloperStoreSkinDataHelper"):ReqSaveSkinProducts()
end

function NewDeveloperStoreInterface:SaveLocalVipInfoData(callfun)
  local savadata = {}
  savadata.Vipinfo = self.VipInfo.Vipinfo
  if self:StoreFileSave(savadata, self.mapid) then
    if callfun then
      callfun(0)
    end
  else
    if callfun then
      callfun(-1)
    end
    print("SaveLocalVipInfoData Vipinfo err")
  end
end

function NewDeveloperStoreInterface:SaveLocalInfoData(callfun)
  local savadata = {}
  savadata.Vipinfo = self.VipInfo.Vipinfo
  savadata.Adinfo = self.AdInfo.Adinfo
  savadata.Welfareinfo = self.WelfareInfo.Welfareinfo
  if self:StoreFileSave(savadata, self.mapid) then
    if callfun then
      callfun(0)
    end
  else
    if callfun then
      callfun(-1)
    end
    print("SaveLocalVipInfoData Vipinfo err")
  end
end

function NewDeveloperStoreInterface:SaveRemoteVipInfoData(lmapid, param, callfun)
  if param and param.Vipinfo then
    if next(param.Vipinfo) ~= nil then
      GetInst("NewDeveloperStoreServer"):SetVipInfo(param.Vipinfo.desc, param.Vipinfo.info, lmapid, param.Vipinfo.updown, function(code, msg)
        if callfun then
          callfun(code)
        end
      end)
    else
      if callfun then
        callfun(-1)
      end
      print("SaveRemoteVipInfoData Vipinfo isnil")
    end
  else
    print("SaveRemoteVipInfoData Vipinfo isnil")
  end
end

function NewDeveloperStoreInterface:SaveRemoteWelfareInfoData(lmapid, param, callfun)
  if param and param.Welfareinfo then
    if next(param.Welfareinfo) ~= nil then
      GetInst("NewDeveloperStoreServer"):SetWelfareInfo(lmapid, 2, param.Welfareinfo.config, function(code, msg)
        if callfun then
          callfun(code)
        end
      end)
    else
      if callfun then
        callfun(-1)
      end
      print("SaveRemoteWelfareInfoData Welfareinfo isnil")
    end
  else
    print("SaveRemoteWelfareInfoData Welfareinfo isnil")
  end
end

function NewDeveloperStoreInterface:SaveRemoteAdInfoData(lmapid, param, callfun)
  if param and param.Adinfo then
    if next(param.Adinfo) ~= nil then
      GetInst("NewDeveloperStoreServer"):SetWelfareInfo(lmapid, 3, param.Adinfo.config, function(code, msg)
        if callfun then
          callfun(code)
        end
      end)
    else
      if callfun then
        callfun(-1)
      end
      print("SaveRemoteAdInfoData Adinfo isnil")
    end
  else
    print("SaveRemoteAdInfoData Adinfo isnil")
  end
end

function NewDeveloperStoreInterface:GetCurrentVipCalssName()
  if self.StoreType == 1 then
    return self.EditFileName[1]
  else
    return self.RunFileName[1]
  end
end

function NewDeveloperStoreInterface:GetCurrentCalssName(index)
  if self.StoreType == 1 then
    return self.EditFileName[index]
  else
    return self.RunFileName[index]
  end
end

function NewDeveloperStoreInterface:GetCurrentVipFromName()
  if self.StoreType == 1 then
    return self.EditFromName[1]
  else
    return self.RunFromName[1]
  end
end

function NewDeveloperStoreInterface:GetCurrentFromName(index)
  if self.StoreType == 1 then
    return self.EditFromName[index]
  else
    return self.RunFromName[index]
  end
end

function NewDeveloperStoreInterface:GetShowType(storeType)
  self.StoreType = storeType
  local showtype = 0
  if storeType == 1 then
    local iswhite = self:GetOpenType()
    if iswhite then
      showtype = 3
    else
      showtype = self:GetCurrentShowType(true)
    end
  else
    showtype = self:GetCurrentShowType()
  end
  return showtype
end

function NewDeveloperStoreInterface:GetCurrentShowType(isedit)
  local showtype = 0
  local vipshowtype = self:CheckVip(isedit)
  local Welfareshowtype = self:CheckWelfare(isedit)
  if vipshowtype and Welfareshowtype then
    showtype = 3
  elseif vipshowtype then
    showtype = 1
  elseif Welfareshowtype then
    showtype = 2
  end
  return showtype
end

function NewDeveloperStoreInterface:CheckVip(isedit)
  local show = false
  if isedit then
    if self.VipInfo and self.VipInfo.Vipinfo and next(self.VipInfo.Vipinfo) ~= nil then
      show = true
    end
  elseif self.islocalData then
    if self.VipInfo and self.VipInfo.Vipinfo and self.VipInfo.Vipinfo.updown and self.VipInfo.Vipinfo.updown == 1 then
      show = true
    end
  elseif self.VipInfo and self.VipInfo.Vipinfo and self.VipInfo.Vipinfo.updown and self.VipInfo.Vipinfo.updown == 1 and self.VipInfo.Vipinfo.state and self.VipInfo.Vipinfo.state == 2 then
    show = true
  end
  return show
end

function NewDeveloperStoreInterface:CheckExchange(isedit)
  if isedit then
    return self:GetConfigNum(self.AdInfo.Adinfo) > 0
  else
    return 0 < self:GetConfigOpenNum(self.AdInfo.Adinfo)
  end
end

function NewDeveloperStoreInterface:CheckWelfare(isedit)
  if isedit then
    return self:GetConfigNum(self.WelfareInfo.Welfareinfo) > 0
  else
    return 0 < self:GetConfigOpenNum(self.WelfareInfo.Welfareinfo)
  end
end

function NewDeveloperStoreInterface:CreatePage(param)
  GetInst("MiniUIManager"):UniversalCratePage(self.pageInfo, param, 1006)
end

function NewDeveloperStoreInterface:OPenFrom(index, param)
  local cparam = {}
  cparam.name = self:GetCurrentFromName(index)
  cparam.classlua = self:GetCurrentCalssName(index) .. "AutoGen"
  cparam.packagename = "NewDeveloperStore"
  cparam.index = index
  cparam.param = param or self:GetParam(index)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_shop",
    "miniui/miniworld/NewDeveloperStore"
  })
  if not self.pageInfo[index] then
    self:CreatePage(cparam)
  elseif cparam.name == "SkinMain" and IsDeveloperStoreModeEdit() then
    cparam.param.bNoRefresh = true
  end
  self:ShowPage(index, cparam.param)
end

function NewDeveloperStoreInterface:IndexFromIsShow(index)
  if self.pageInfo[index] then
    return self.pageInfo[index].obj:isVisible()
  end
  return false
end

function NewDeveloperStoreInterface:FromIsShow()
  for k, v in pairs(self.pageInfo) do
    if k and v and v.obj:isVisible() then
      return true
    end
  end
  return false
end

function NewDeveloperStoreInterface:GetParam(index)
  local param = {}
  param.Storetype = self.StoreType
  param.isUpload = self.Upload
  param.mapid = self.mapid
  param.authorUin = self.authoruin
  if index == 1 then
    param.para = {}
    param.para.Vipinfo = self.VipInfo
  elseif index == 2 then
    param.para = {}
    param.para.WelfareInfo = {}
    param.para.WelfareInfo.para1 = {}
    param.para.WelfareInfo.para2 = {}
    param.para.WelfareInfo.para1.Adinfo = self.AdInfo
    param.para.WelfareInfo.para2.Welfareinfo = self.WelfareInfo
  end
  return param
end

function NewDeveloperStoreInterface:CloseAll()
  GetInst("MiniUIManager"):UniversalCloseAll(self.pageInfo)
end

function NewDeveloperStoreInterface:HideCurrentFrom()
  if self.pageInfo[self.currentPage] then
    self.pageInfo[self.currentPage].obj:setVisible(false)
  end
end

function NewDeveloperStoreInterface:ShowPage(page, param)
  if GetInst("MiniUIManager"):UniversalShowPage(self.pageInfo, page, param, self.currentPage) then
    self.currentPage = page
  end
end

function NewDeveloperStoreInterface:CloseCurrentFrom(index)
  local classname = self:GetCurrentCalssName(index)
  GetInst("MiniUIManager"):CloseUI(classname .. "AutoGen")
end

function NewDeveloperStoreInterface:CloseVip()
  local classname = self:GetCurrentVipCalssName()
  GetInst("MiniUIManager"):CloseUI(classname .. "AutoGen")
end

function NewDeveloperStoreInterface:GetMapidAndUin()
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  return mapId, authorUin
end

function NewDeveloperStoreInterface:LoadingSetItemIcon(icon, itemId)
  if not tolua.isnull(icon) and itemId then
    MiniuiSetItemIcon(itemId, icon)
  end
end

function NewDeveloperStoreInterface:MapIsUpload(mapid)
  local worldDesc = AccountManager:findWorldDescIncludeFromowid(mapid)
  if worldDesc then
    local worldopen = worldDesc.open
    if worldopen ~= 0 then
      return true
    elseif worldDesc.realowneruin and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  elseif 0 < AccountManager:getMultiPlayer() and not IsRoomOwner() then
    return true
  end
  return false
end

function NewDeveloperStoreInterface:GetMapInfoDir(owid)
  if not owid then
    return nil
  end
  if AccountManager and AccountManager.getSpecialType and 1 == AccountManager:getSpecialType() then
    return "data/homegarden/homegarden_map/w" .. tostring(owid) .. "/"
  end
  return "data/w" .. tostring(owid) .. "/"
end

function NewDeveloperStoreInterface:DeveloperStoreGetCurOwid()
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc then
    return wdesc.worldid
  end
end

function NewDeveloperStoreInterface:GetMapInfoStoreVipInfoFilePath(owid)
  local dir = self:GetMapInfoDir(owid)
  if dir then
    return dir .. "storeVipInfo"
  else
    return nil
  end
end

function NewDeveloperStoreInterface:GetCurOwid()
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc then
    return wdesc.worldid
  end
end

function NewDeveloperStoreInterface:DeveloperStoreIsExit()
  local wid = self:GetCurOwid()
  local path = self:GetMapInfoStoreVipInfoFilePath(wid)
  if path then
    return gFunc_isFileExist(path)
  else
    return false
  end
end

function NewDeveloperStoreInterface:GetPack()
  local mp = gPackages.MessagePack
  if mp then
    mp.set_number("float")
    mp.set_array("without_hole")
    if mp.setPackerDecimal then
      mp.setPackerDecimal(mp)
      return mp
    end
  end
  return nil
end

function NewDeveloperStoreInterface:StoreFileSave(tabledata, wid)
  local filepath = self:GetMapInfoStoreVipInfoFilePath(wid)
  if filepath == nil or tabledata == nil then
    return false
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, tabledata)
  if ok and jsonstr then
    local mp = self:GetPack()
    if mp then
      jsonstr = jsonstr and mp.pack(jsonstr)
      if xxtea then
        local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
        gFunc_deleteStdioFile(filepath)
        return gFunc_writeTxtFile(filepath, b64string)
      end
    end
  end
  return false
end

function NewDeveloperStoreInterface:StoreFileRead(wid)
  local filepath = self:GetMapInfoStoreVipInfoFilePath(wid)
  if filepath then
    local b64string = gFunc_readTxtFile(filepath)
    if xxtea and b64string ~= "" then
      local Str = xxtea.decrypt(b64string, string.len(b64string), "b64")
      local mp = self:GetPack()
      local jsonStr = Str
      if mp then
        jsonStr = mp.unpack(Str)
      end
      local ret, data = pcall(JSON.decode, JSON, jsonStr)
      return ret, data
    end
  end
  return false, nil
end

function NewDeveloperStoreInterface:GetVipLevel()
  local level = -1
  if self.VipThree then
    level = 3
  elseif self.VipOne then
    level = 1
  else
    local bVip = GetInst("MembersSysMgr"):IsMemberByUin(AccountManager:getUin())
    if bVip then
      level = 0
    end
  end
  return level
end

function NewDeveloperStoreInterface:SetVip(store)
  local level = -1
  if store == 1 then
    self.VipOne = true
    level = 1
  elseif store == 2 then
    self.VipThree = true
    level = 3
  else
    local bVip = GetInst("MembersSysMgr"):IsMemberByUin(AccountManager:getUin())
    if bVip then
      level = 0
    end
  end
  OnMiniVipTriggerEvent(AccountManager:getUin(), level)
end

function NewDeveloperStoreInterface:GetVipCustnum(timelen)
  local Custnum = 0
  for k, v in pairs(ns_business_config.vip_cfg.VipCardBuy) do
    if v.exptime == timelen and v.subscribe == 0 and v.cost_type == 2 then
      Custnum = v.cost_num
    end
  end
  return Custnum
end

function NewDeveloperStoreInterface:GetItemNameAndDesc(itemid)
  local def = ModEditorMgr:getItemDefById(itemid) or ModEditorMgr:getBlockItemDefById(itemid) or ItemDefCsv:get(itemid)
  if def then
    local newDesc = GenerateUBBStr(ReplaceItemIdToItemName(def.Desc))
    return def.Name, newDesc
  end
end

function NewDeveloperStoreInterface:GetOpenType()
  local on = true
  if ns_version then
    on = check_apiid_ver_conditions(ns_version.display_developstore_vipset, false)
  end
  return on
end

function NewDeveloperStoreInterface:VipSetReport(button, Action, standby1)
  local reportParam = {}
  reportParam.cid = tostring(self.mapid)
  reportParam.uid = tostring(self.authoruin)
  if standby1 then
    reportParam.standby1 = tostring(standby1)
  end
  standReportEvent(6002, "PROP_DEVELOPERVIPMANAGE", button, Action, reportParam)
end

function NewDeveloperStoreInterface:VipShowReport(button, Action, standby1)
  local reportParam = {}
  reportParam.cid = tostring(self.mapid)
  if standby1 then
    reportParam.standby1 = tostring(standby1)
  end
end

function NewDeveloperStoreInterface:DealVipSetInfoString(str)
  if not str then
    return
  end
  local objProp = string.split(str, ",")
  for k, v in pairs(objProp) do
    v = string.gsub(v, "{'", "")
    v = string.gsub(v, "'}", "")
    local bchar = ""
    local cs = ""
    if 0 < #v then
      bchar = string.byte(v, 1)
      cs = string.char(bchar)
      if cs == "'" then
        if #v == 1 then
          v = ""
        else
          v = string.sub(v, 2, #v)
        end
      end
    end
    if 0 < #v then
      bchar = string.byte(v, #v)
      cs = string.char(bchar)
      if cs == "'" then
        if #v == 1 then
          v = ""
        else
          v = string.sub(v, 1, #v - 1)
        end
      end
    end
    objProp[k] = v
  end
  return objProp
end

function NewDeveloperStoreInterface:ReshNum(framtype)
  local tips = getglobal("DeveloperStoreMapPurchaseFrameNumberTips")
  if self:IndexFromIsShow(1) then
    tips:Hide()
  elseif self:IndexFromIsShow(2) then
    if framtype then
      if framtype == 1 then
        tips:Show()
        tips:SetText(GetS(21662) .. self:GetAdNum() .. "/" .. self:GetAdLimit())
      elseif framtype == 2 then
        tips:Show()
        tips:SetText(GetS(21662) .. self:GetWelfareNum() .. "/" .. self:GetWelfareLimit())
      else
        tips:Hide()
      end
    else
      tips:Hide()
    end
  elseif self:IndexFromIsShow(3) then
    tips:Show()
    tips:SetText(GetS(21662) .. GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinCfgNum() .. "/" .. GetInst("NewDeveloperStoreSkinDataHelper"):GetMaxSkinCfgLimit())
  else
    tips:Show()
    tips:SetText(DeveloperGetLimtStr())
  end
end

function NewDeveloperStoreInterface:GetAdNum()
  return self:GetConfigNum(self.AdInfo.Adinfo)
end

function NewDeveloperStoreInterface:GetWelfareNum()
  return self:GetConfigNum(self.WelfareInfo.Welfareinfo)
end

function NewDeveloperStoreInterface:GetVipNum()
  if next(self.VipInfo.Vipinfo) ~= nil then
    return 1
  end
  return 0
end

function NewDeveloperStoreInterface:GetConfigNum(info)
  if info.config then
    local ret, result = pcall(JSON.decode, JSON, info.config)
    if ret and result then
      return #result
    end
    return 0
  else
    return 0
  end
end

function NewDeveloperStoreInterface:GetConfigOpenNum(info)
  if info.config then
    local ret, result = pcall(JSON.decode, JSON, info.config)
    if ret and result then
      local upinfos = {}
      local svrTime = getServerNow()
      for k, v in pairs(result) do
        if v.open == 1 then
          if v.ctype and v.ctype >= self.ctypeTbl.ct_consume_money and v.ctype <= self.ctypeTbl.ct_consume_minidian then
            local valid = true
            if v.limit_stime and v.limit_day and utils.ts2day(v.limit_stime + v.limit_day * 86400) - utils.ts2day(svrTime) <= 0 then
              valid = false
            end
            if valid then
              table.insert(upinfos, v)
            end
          else
            table.insert(upinfos, v)
          end
        end
      end
      return #upinfos
    end
    return 0
  else
    return 0
  end
end

function NewDeveloperStoreInterface:GetAdLimit()
  return 99
end

function NewDeveloperStoreInterface:GetWelfareLimit()
  return 30
end

function NewDeveloperStoreInterface:WelfareSetReport(button, Action, standby1)
  local reportParam = {}
  reportParam.cid = tostring(self.mapid)
  reportParam.uid = tostring(self.authoruin)
  if standby1 then
    reportParam.standby1 = tostring(standby1)
  end
  standReportEvent(6002, "PROP_AWARDMANAGE", button, Action, reportParam)
end

function NewDeveloperStoreInterface:WelfareReport(button, Action, standby1)
  local reportParam = {}
  reportParam.cid = tostring(self.mapid)
  if standby1 then
    reportParam.standby1 = tostring(standby1)
  end
  standReportEvent(6002, "PROP_AWARD", button, Action, reportParam)
end

function NewDeveloperStoreInterface:SetLikeAndDislike(like, disLike)
  self.like = like
  self.disLike = disLike
end

function NewDeveloperStoreInterface:GetLikeState()
  if self.like ~= nil and self.disLike ~= nil and (self.like or self.disLike) then
    return true
  end
  return false
end

function NewDeveloperStoreInterface:SetComment(comment)
  self.comment = comment
end

function NewDeveloperStoreInterface:GetComment()
  if self.comment and self.comment.comment1 and self.comment.comment1 > 0 then
    return true
  end
  return false
end

function NewDeveloperStoreInterface:CheckDevelopStoreWelfareBtnState(config, ids, mapid)
  local canReceiveWalfare = {}
  for i, v in ipairs(config) do
    local isfind = false
    for j, v1 in ipairs(ids) do
      if v.id == v1 then
        isfind = true
        break
      end
    end
    if not isfind then
      table.insert(canReceiveWalfare, v)
    end
  end
  local likestate = self:GetLikeState()
  local commentstate = self:GetComment()
  local redpointnum = 0
  for key, value in pairs(canReceiveWalfare) do
    if self:CheckReceiveBtnState(value.ctype, mapid, likestate, commentstate) then
      redpointnum = redpointnum + 1
    end
  end
  if 0 < redpointnum then
    getglobal("GongNengFrameDeveloperStoreBtnRedTag"):Show()
    getglobal("DeveloperStoreSkuFramePropTypeFrameWelfareRedTag"):Show()
  else
    getglobal("GongNengFrameDeveloperStoreBtnRedTag"):Hide()
    getglobal("DeveloperStoreSkuFramePropTypeFrameWelfareRedTag"):Hide()
  end
end

function NewDeveloperStoreInterface:CheckReceiveBtnState(ctype, mapid, likestate, commentstate)
  local now_time = getServerTime()
  local timeTable = os.date("*t", now_time)
  local time = 0
  local wday = timeTable.wday - 2
  if wday < 0 then
    wday = 6
  end
  if ctype == self.ctypeTbl.ct_login_hour then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day,
      hour = timeTable.hour,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_login_day then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_login_week then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day - wday,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_login_month then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = 1,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_evaluate_map then
    if likestate then
      return true
    end
  elseif ctype == self.ctypeTbl.ct_comment then
    if commentstate then
      return true
    end
  elseif ctype == self.ctypeTbl.ct_collect_map then
    if IsMapCollected(mapid, "any") then
      return true
    end
  elseif ctype >= self.ctypeTbl.ct_consume_money and ctype <= self.ctypeTbl.ct_consume_minidian then
    return false
  elseif ctype == self.ctypeTbl.ct_new_player_welfare then
    return true
  end
  if ctype < self.ctypeTbl.ct_evaluate_map and now_time >= time then
    return true
  end
  return false
end

function NewDeveloperStoreInterface:GetWelfareRedPoint(mapId, authorUin)
  GetInst("NewDeveloperStoreServer"):GetWelfareInfo(mapId, 2, authorUin, function(code, msg, data)
    if code == 0 and next(data) then
      local welfarecofig = {}
      if data.config and data.ids then
        for _, v in ipairs(data.config) do
          if v.open == 1 then
            table.insert(welfarecofig, v)
          end
        end
        self:CheckDevelopStoreWelfareBtnState(welfarecofig, data.ids, mapId)
      end
    end
  end)
end

function NewDeveloperStoreInterface:IsFristReqDeveloperStoreRedPoint()
  return self.fristReqRedpoint
end

function NewDeveloperStoreInterface:SetFristReqDeveloperStoreRedPoint(val)
  self.fristReqRedpoint = val
end

function NewDeveloperStoreInterface:IsConditionReqComment(mapId)
  local isfind = false
  local allReqCommentMapID = GetInst("DevelopStoreDataManager"):GetDeveloperStoreReqRedPoint()
  local uin = AccountManager:getUin()
  local reqCommentMapID = allReqCommentMapID[uin] or {}
  for k, v in pairs(reqCommentMapID) do
    if k == mapId then
      isfind = true
      break
    end
  end
  if isfind and reqCommentMapID[mapId] then
    if getServerTime() > reqCommentMapID[mapId] then
      return true
    else
      return false
    end
  else
    return true
  end
end

function NewDeveloperStoreInterface:IsDeveloperMap()
  if WorldMgr and WorldMgr:getGameMode() == g_WorldType.OWTYPE_GAMEMAKER_RUN and not GetInst("MiniUIManager"):IsShown("ExitGameMenuAutoGen") then
    return true
  end
  return false
end

function NewDeveloperStoreInterface:ReqDeveloperStoreBtnRedPoint()
  if not self.initlikeStateCall then
    self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "INIT_LIKESTATE", function(context)
      threadpool:delay(1, function()
        if self:IsDeveloperMap() then
          local mapId, authorUin = GetMapIdAndUin()
          if self:IsConditionReqComment(mapId) then
            local paramData = context:GetParamData()
            self:SetLikeAndDislike(paramData.like, paramData.dislike)
            local reqCommentIntervalTime = 300
            GetInst("NewDeveloperStoreServer"):HaveComment(mapId, function(haveComment)
              local reqCommentTime = getServerTime() + reqCommentIntervalTime
              GetInst("DevelopStoreDataManager"):SetDeveloperStoreReqRedPoint(mapId, reqCommentTime)
              self:SetComment(haveComment)
              self:GetWelfareRedPoint(mapId, authorUin)
            end)
          else
            self:GetWelfareRedPoint(mapId, authorUin)
          end
        end
      end)
    end)
  end
end

function NewDeveloperStoreInterface:CheckCondition(ctype, mapid, haveOParation, haveComment)
  local now_time = getServerTime()
  local timeTable = os.date("*t", now_time)
  local time = 0
  local wday = timeTable.wday - 2
  if wday < 0 then
    wday = 6
  end
  if ctype == self.ctypeTbl.ct_login_hour then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day,
      hour = timeTable.hour,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_login_day then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_login_week then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day - wday,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_login_month then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = 1,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == self.ctypeTbl.ct_evaluate_map then
    if haveOParation then
      return true
    end
  elseif ctype == self.ctypeTbl.ct_comment then
    if haveComment then
      return true
    end
  elseif ctype == self.ctypeTbl.ct_collect_map then
    if IsMapCollected(mapid, "any") then
      return true
    end
  elseif ctype >= self.ctypeTbl.ct_consume_money and ctype <= self.ctypeTbl.ct_consume_minidian then
    return true
  elseif ctype == self.ctypeTbl.ct_new_player_welfare then
    return true
  end
  if ctype < self.ctypeTbl.ct_evaluate_map and now_time >= time then
    return true
  end
  return false
end

function NewDeveloperStoreInterface:DealShowItemNmae(name)
  local lenth, aNum, hNum = EditUtf8Len(name)
  local result = name
  if 10 < lenth then
    result = EditSubString(name, 10) .. "..."
  end
  return result
end
