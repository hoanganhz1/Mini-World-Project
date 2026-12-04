local DevelopStoreMainModel = Class("DevelopStoreMainModel", ClassList.UIBaseModel)

function DevelopStoreMainModel:Create(param)
  return ClassList.DevelopStoreMainModel.new(param)
end

function DevelopStoreMainModel:Init(param)
  self.super:Init(param)
  self.mapId = 0
  self.authorUin = 0
  self.RunRightClassNames = {
    {
      classname = "StoreFromComment"
    },
    {
      classname = "VIPCommentComment"
    },
    {
      classname = "WelfareFromComment"
    },
    {
      classname = "HouseFromComment"
    }
  }
  self.EditRightClassNames = {
    {
      classname = "StoreFromComment"
    },
    {
      classname = "VipFromComment"
    },
    {
      classname = "WelfareFromComment"
    }
  }
  self.lefNames = {
    "\233\129\147\229\133\183",
    "\229\164\167\228\188\154\229\145\152",
    "\231\166\143\229\136\169"
  }
  self.skus = {}
  self.skus.skus = {}
  self.Groups = {}
  self.Groups.Groups = {}
  self.Vipinfo = {}
  self.Vipinfo.Vipinfo = {}
  self.Wareinfo = {}
  self.Wareinfo.Wareinfo = {}
end

function DevelopStoreMainModel:InitData()
end

function DevelopStoreMainModel:GetClassName(index)
  if self.data.incomingParam.Storetype == 1 then
    return self.EditRightClassNames[index].classname
  elseif self.data.incomingParam.Storetype == 2 then
    return self.RunRightClassNames[index].classname
  end
end

function DevelopStoreMainModel:GetLefName(index)
  return self.lefNames[index]
end

function DevelopStoreMainModel:GetLefNames()
  return self.lefNames
end

function DevelopStoreMainModel:GetParam(index, callfun)
  local param = {}
  param.Storetype = self.data.incomingParam.Storetype
  param.authorUin = self.data.incomingParam.authoruin
  param.mapid = self.data.incomingParam.mapid
  param.isUpload = self.data.incomingParam.isUpload
  self:GetPageParam(index, function(para)
    if callfun then
      param.para = para
      callfun(param)
    end
  end)
end

function DevelopStoreMainModel:GetPageParam(index, callfun)
  local para = {}
  if index == 1 then
    self:GetStoreItemParam(para, callfun)
  elseif index == 2 then
    self:GetVipParam(para, callfun)
  elseif index == 3 then
    self:GetWareParam(para, callfun)
  end
end

function DevelopStoreMainModel:GetStoreItemParam(para, callfun)
  if #self.skus == 0 and #self.Groups == 0 then
    if self:GetIsUpLoad() then
      self:InitRemoteStoreItemData()
    else
      self:InitLoacalData()
    end
  end
  para.skus = self.skus
  para.Groups = self.Groups
  if callfun then
    callfun(para)
  end
end

function DevelopStoreMainModel:GetVipParam(para, callfun)
  if #self.Vipinfo == 0 then
    if self:GetIsUpLoad() then
      self:InitRemoteVipinfo(function()
        para.Vipinfo = self.Vipinfo
        if callfun then
          call(para)
        end
      end)
    else
      self:InitLoacalData()
      para.Vipinfo = self.Vipinfo
      if callfun then
        callfun(para)
      end
    end
  else
    para.Vipinfo = self.Vipinfo
    if callfun then
      callfun(para)
    end
  end
end

function DevelopStoreMainModel:GetWareParam(para, callfun)
  if #self.Wareinfo.Wareinfo == 0 then
    if self:GetIsUpLoad() then
      self:InitRemoteWareinfo(function()
        para.Wareinfo = self.Wareinfo
        if callfun then
          callfun(para)
        end
      end)
    else
      self:InitLoacalData()
      para.Wareinfo = self.Wareinfo
      if callfun then
        callfun(para)
      end
    end
  else
    para.Wareinfo = self.Wareinfo
    if callfun then
      callfun(para)
    end
  end
end

function DevelopStoreMainModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function DevelopStoreMainModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function DevelopStoreMainModel:GetMapid()
  return self.data.incomingParam.mapid
end

function DevelopStoreMainModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function DevelopStoreMainModel:InitLoacalData()
  local path = GetInst("NewDeveloperStoreInterface"):GetMapInfoStoreVipInfoFilePath(self:GetMapid())
  if path and gFunc_isFileExist(path) then
    local readtype, data = GetInst("NewDeveloperStoreInterface"):StoreFileRead(self:GetMapid())
    if readtype then
      for k, v in pairs(data) do
        if k == "Sku" then
          self.skus.skus = v
        elseif k == "Groups" then
          self.Groups.Groups = v
        elseif k == "Vipinfo" then
          self.Vipinfo.Groups = v
        elseif k == "Wareinfo" then
          self.Wareinfo.Wareinfo = v
        end
      end
    end
  end
end

function DevelopStoreMainModel:InitRemoteStoreItemData()
  local code, list = GetInst("DevelopStoreDataManager"):SyncGetMapStoreItemList(self:GetAuthorUin(), self:GetMapid(), false)
  if code == ErrorCode.OK and list then
    self.skus.skus = deep_copy_table(list)
  end
  code, list = AccountManager:dev_mapstore_get_itemgroup_list(self:GetAuthorUin(), self:GetMapid(), false)
  if code == ErrorCode.OK and list then
    self.Groups.Groups = deep_copy_table(list)
  end
end

function DevelopStoreMainModel:SaveLocalDate()
  local savadata = {}
  savadata.Sku = self.skus.skus
  savadata.Groups = self.Groups.Groups
  savadata.Vipinfo = self.Vipinfo.Vipinfo
  savadata.Wareinfo = self.Wareinfo.Wareinfo
  if GetInst("NewDeveloperStoreInterface"):StoreFileSave(savadata, self:GetMapid()) then
  else
  end
end

function DevelopStoreMainModel:SaveRemoteGroups()
  local code = AccountManager:dev_mapstore_set_itemgroup_list(self:GetAuthorUin(), self:GetMapid(), self.Groups.Groups)
  if code ~= ErrorCode.OK then
    print("hx SaveRemoteGroup  groups err")
  end
end

function DevelopStoreMainModel:SaveRemoteItems()
  local code = AccountManager:dev_mapstore_set_iteminfo_list(self:GetAuthorUin(), self:GetMapid(), self.skus.skus)
  if code ~= ErrorCode.OK then
    print("hx SaveRemoteItems  skuItems err")
  end
end

function DevelopStoreMainModel:SaveRemoteVipinfo(callfun)
  if self.Vipinfo then
    GetInst("NewDeveloperStoreServer"):SetVipInfo(self.Vipinfo.Vipinfo.desc, self.Vipinfo.Vipinfo.info, self:GetMapid(), self.Vipinfo.Vipinfo.updown, function(code, msg)
      if callfun then
        callfun()
      end
    end)
  end
end

function DevelopStoreMainModel:SaveRemoteWareinfo(callfun)
  if self.Wareinfo then
    GetInst("NewDeveloperStoreServer"):SetWelfareInfo(self:GetMapid(), 1, self.Wareinfo.Wareinfo.adInfo, function(code, msg)
      if code ~= 0 then
        print("set adInfo fail code ", code, msg)
      end
      GetInst("NewDeveloperStoreServer"):SetWelfareInfo(self:GetMapid(), 2, self.Wareinfo.Wareinfo.WareInfo, function(lcode, lmsg)
        if code ~= 0 then
          print("set WareInfo fail code ", lcode, lmsg)
        end
      end)
    end)
  end
end

function DevelopStoreMainModel:InitRemoteWareinfo(callfun)
  GetInst("NewDeveloperStoreServer"):GetVipInfo(self:GetMapid(), 1, self:GetAuthorUin(), function(code, msg, data)
    if code ~= 0 then
      self.Wareinfo.Wareinfo.adInfo = {}
    else
      self.Wareinfo.Wareinfo.adInfo.config = data.config
    end
    GetInst("NewDeveloperStoreServer"):GetVipInfo(self:GetMapid(), 1, self:GetAuthorUin(), function(lcode, lmsg, ldata)
      if code ~= 0 then
        self.Wareinfo.Wareinfo.WareInfo = {}
      else
        self.Wareinfo.Wareinfo.WareInfo.config = data.config
      end
      if callfun then
        callfun()
      end
    end)
  end)
end

function DevelopStoreMainModel:InitRemoteVipinfo(callfun)
  GetInst("NewDeveloperStoreServer"):GetVipInfo(self:GetAuthorUin(), self:GetMapid(), function(code, msg, data)
    if code ~= 0 then
      self.Vipinfo.Vipinfo = {}
    else
      self.Vipinfo.Vipinfo.desc = data.txt
      self.Vipinfo.Vipinfo.info = data.config
      self.Vipinfo.Vipinfo.state = data.state
      self.Vipinfo.Vipinfo.updown = data.open
    end
    if callfun then
      callfun()
    end
  end)
end

function DevelopStoreMainModel:SaveData(StoreSetChange, VipSetChange, WelfareSetChange, callfun)
  if self:GetIsUpLoad() then
    if StoreSetChange then
      self:SaveRemoteGroups()
      self:SaveRemoteItems()
      if not VipSetChange and not VipSetChange and callfun then
        callfun()
      end
    end
    if VipSetChange then
      self:SaveRemoteVipinfo(function()
        if WelfareSetChange then
          self:SaveRemoteWareinfo(function()
            if callfun then
              callfun()
            end
          end)
        elseif callfun then
          callfun()
        end
      end)
    end
    if not VipSetChange and WelfareSetChange then
      self:SaveRemoteWareinfo(function()
        if callfun then
          callfun()
        end
      end)
    end
  elseif StoreSetChange or VipSetChange or WelfareSetChange then
    self:SaveLocalDate()
    if callfun then
      callfun()
    end
  end
end
