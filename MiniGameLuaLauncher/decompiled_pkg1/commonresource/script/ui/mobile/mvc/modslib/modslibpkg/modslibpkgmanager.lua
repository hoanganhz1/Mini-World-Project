local ModsLibPkgManager = Class("ModsLibPkgManager")
local instance

function ModsLibPkgManager:GetInst()
  if instance == nil then
    instance = ClassList.ModsLibPkgManager.instance()
  end
  return instance
end

function ModsLibPkgManager:Init()
  self.data = {}
  self.data.tmpPkgInfo = {}
  self.data.isEditPluginInMapModPkg = false
  self.data.isPluginModify = false
  self.data.isAddPluginFinished = false
  self.data.enterType = -1
end

function ModsLibPkgManager:SaveTmpPkgPluginInfo(pluginInfo)
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.pluginInfo = pluginInfo
  setkv("pluginInfo", self.data.tmpPkgInfo.pluginInfo, mapId .. "_TmpPkgInfo")
end

function ModsLibPkgManager:LoadTmpPkgPluginInfo()
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.pluginInfo = getkv("pluginInfo", mapId .. "_TmpPkgInfo")
  return self.data.tmpPkgInfo.pluginInfo
end

function ModsLibPkgManager:SavePkgRedSignInfo(signInfo)
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.redsignInfo = signInfo
  setkv("redsignInfo", self.data.tmpPkgInfo.redsignInfo, mapId .. "_TmpPkgInfo")
end

function ModsLibPkgManager:LoadPkgRedSignInfo()
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.redsignInfo = getkv("redsignInfo", mapId .. "_TmpPkgInfo")
  return self.data.tmpPkgInfo.redsignInfo
end

function ModsLibPkgManager:SaveTmpPkgInfo(pkgInfo)
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.pkgInfo = pkgInfo
  setkv("pkgInfo", self.data.tmpPkgInfo.pkgInfo, mapId .. "_TmpPkgInfo")
end

function ModsLibPkgManager:LoadTmpPkgInfo()
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.pkgInfo = getkv("pkgInfo", mapId .. "_TmpPkgInfo")
  return self.data.tmpPkgInfo.pkgInfo
end

function ModsLibPkgManager:SaveTmpIsAddPluginFinished(isAddPluginFinished)
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.isAddPluginFinished = isAddPluginFinished
  setkv("isAddPluginFinished", self.data.tmpPkgInfo.isAddPluginFinished, mapId .. "_TmpPkgInfo")
end

function ModsLibPkgManager:LoadTmpIsAddPluginFinished()
  local mapId = CurWorld and CurWorld:getOWID() or 0
  self.data.tmpPkgInfo.isAddPluginFinished = getkv("isAddPluginFinished", mapId .. "_TmpPkgInfo")
  return self.data.tmpPkgInfo.isAddPluginFinished
end

function ModsLibPkgManager:SetEnterType(type)
  self.data.enterType = type
end

function ModsLibPkgManager:IsNeedFilterCustomItem()
  return self.data.enterType == 2
end

function ModsLibPkgManager:GetTmpPkgInfo()
  local list = self.data.tmpPkgInfo.pluginInfo
  if list == nil then
    list = self:LoadTmpPkgPluginInfo()
  end
  return list
end

function ModsLibPkgManager:SelectCustomPluginsByType(type)
  local retList = {}
  local list = self:GetTmpPkgInfo()
  if list == nil or list[type] == nil then
    return {}
  end
  list = list[type]
  for index, value in ipairs(list) do
    if value.CopyID > 0 then
      table.insert(retList, {
        ID = value.ID
      })
    end
  end
  return retList
end

function ModsLibPkgManager:SelectCustomBlockPlugins()
  return self:SelectCustomPluginsByType(2)
end

function ModsLibPkgManager:SelectCustomActorPlugins()
  return self:SelectCustomPluginsByType(3)
end

function ModsLibPkgManager:SelectCustomItemPlugins()
  return self:SelectCustomPluginsByType(4)
end

function ModsLibPkgManager:SelectCustomCraftingPlugins()
  return self:SelectCustomPluginsByType(5)
end

function ModsLibPkgManager:SelectCustomfruencePlugins()
  return self:SelectCustomPluginsByType(6)
end

function ModsLibPkgManager:SelectCustomPlotPlugins()
  return self:SelectCustomPluginsByType(7)
end

function ModsLibPkgManager:SelectCustomStatusPlugins()
  return self:SelectCustomPluginsByType(8)
end

function ModsLibPkgManager:CheckIsEditPluginInPkg()
  if GetInst("MiniUIManager"):IsShown("ModsLibPkgAutoGen") then
    return true
  else
    return false
  end
end

function ModsLibPkgManager:IsModslibPkgScreenShotFrameShown()
  if GetInst("MiniUIManager"):IsShown("ModsLibPkgAutoGen") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ModsLibPkg")
    if not ctrl then
      return
    end
    return ctrl:IsShotFrameShown()
  end
  return false
end

function ModsLibPkgManager:GetIsEditPluginInMapModPkg()
  if self:CheckIsEditPluginInPkg() then
    return self.data.isEditPluginInMapModPkg
  else
    return false
  end
end

function ModsLibPkgManager:SetIsEditPluginInMapModPkg(isEditPluginInMapModPkg)
  self.data.isEditPluginInMapModPkg = isEditPluginInMapModPkg
end

function ModsLibPkgManager:CheckPluginIsEffective(pkgId, pluginInfo)
  return true
end

function ModsLibPkgManager:FilterPkgDefs(defs, enterType, selectPluginType)
  local function getPkgPluginType(enterType, enterPluginType)
    local pluginType = 0
    
    if enterType == 1 then
      if enterPluginType == 1 then
        pluginType = 2
      elseif enterPluginType == 2 then
        pluginType = 4
      elseif enterPluginType == 4 then
        pluginType = 3
      elseif enterPluginType == 5 then
        pluginType = 8
      end
    elseif enterType == 2 then
      if enterPluginType == 1 then
        pluginType = 2
      elseif enterPluginType == 2 then
        pluginType = 4
      elseif enterPluginType == 3 then
        pluginType = 3
      elseif enterPluginType == 6 then
        pluginType = 8
      end
    elseif enterType == 3 then
      if enterPluginType == "blockmodel" then
        pluginType = 2
      elseif enterPluginType == "actormodel" then
        pluginType = 3
      elseif enterPluginType == "itemmodel" then
        pluginType = 4
      elseif enterPluginType == "ai_buff" then
        pluginType = 8
      end
    end
    return pluginType
  end
  
  local function isPkgPlugin(pluginId, pluginTypeInfo, pluginType)
    local flag = false
    for i = 1, #pluginTypeInfo do
      local aPluginFullInfo
      if pluginType == 2 then
        aPluginFullInfo = ModEditorMgr:getBlockDef(i - 1)
      elseif pluginType == 3 then
        aPluginFullInfo = ModEditorMgr:getMonsterDef(i - 1)
      elseif pluginType == 4 then
        aPluginFullInfo = ModEditorMgr:getItemDef(i - 1)
      elseif pluginType == 5 then
        aPluginFullInfo = ModEditorMgr:getCraftingDef(i - 1)
      elseif pluginType == 6 then
        aPluginFullInfo = ModEditorMgr:getFurnaceDef(i - 1)
      elseif pluginType == 7 then
        aPluginFullInfo = ModEditorMgr:getNpcPlotDef(i - 1)
      elseif pluginType == 8 then
        aPluginFullInfo = ModEditorMgr:getStatusDef(i - 1)
      end
      if aPluginFullInfo.ID == pluginId then
        flag = true
        break
      end
    end
    return flag
  end
  
  if self:CheckIsEditPluginInPkg() then
    if enterType == 1 or enterType == 2 then
      local pluginType = getPkgPluginType(enterType, defs.Type)
      local pluginInfo = self:LoadTmpPkgPluginInfo()
      if pluginType and 0 < pluginType and pluginInfo then
        local pluginTypeInfo = pluginInfo[pluginType]
        for i = 1, #defs.Class do
          local aNewDefList = {}
          local aDefList = defs.Class[i].defList
          for j = 1, #aDefList do
            local aDef = aDefList[j]
            if isPkgPlugin(aDef.ID, pluginTypeInfo, pluginType) then
              table.insert(aNewDefList, aDef)
            end
          end
          local aNewIDList = {}
          local aIDList = defs.Class[i].IDList
          for j = 1, #aIDList do
            local aID = aIDList[j]
            if isPkgPlugin(aID, pluginTypeInfo, pluginType) then
              table.insert(aNewIDList, aID)
            end
          end
          defs.Class[i].defList = aNewDefList
          defs.Class[i].IDList = aNewIDList
        end
      end
    else
      local pluginType = getPkgPluginType(enterType, selectPluginType)
      local pluginInfo = self:LoadTmpPkgPluginInfo()
      if pluginType and 0 < pluginType and pluginInfo then
        local pluginTypeInfo = pluginInfo[pluginType]
        for i = 1, #defs do
          local aNewDefList = {}
          local aDefList = defs[i].t
          if type(aDefList) == "table" then
            for j = 1, #aDefList do
              local aDef = aDefList[j]
              local checkId = aDef.ID
              if selectPluginType == "actormodel" then
                checkId = aDef.RelevantID
              end
              if isPkgPlugin(checkId, pluginTypeInfo, pluginType) then
                table.insert(aNewDefList, aDef)
              end
            end
            defs[i].t = aNewDefList
          end
        end
      end
    end
  end
end

function ModsLibPkgManager:ShowPkgPluginTag(param, ui)
  if ui then
    if param and param == true then
      if ui.Show then
        ui:Show()
      elseif ui.setVisible then
        ui:setVisible(true)
      end
    elseif ui.Hide then
      ui:Hide()
    elseif ui.setVisible then
      ui:setVisible(false)
    end
  end
end

function ModsLibPkgManager:SaveMd5BeforeEdit(filename)
  if self:GetPluginModify() == true then
    return
  end
  local path = self.data.rootDir .. "/behavior/" .. filename .. ".json"
  local md5 = gFunc_getSmallFileMd5(path)
  self.data.rootMd5 = md5
end

function ModsLibPkgManager:SaveMd5AfterEdit(filename)
  if self:GetPluginModify() == true then
    return
  end
  local path = self.data.rootDir .. "/behavior/" .. filename .. ".json"
  local md5 = gFunc_getSmallFileMd5(path)
  if self.data.rootMd5 ~= md5 then
    self:SetPluginModify(true)
  end
end

function ModsLibPkgManager:SetPluginModify(isPluginModify)
  self.data.isPluginModify = isPluginModify
end

function ModsLibPkgManager:GetPluginModify()
  return self.data.isPluginModify
end

function ModsLibPkgManager:SaveEditPluginDir(rootDir)
  self.data.rootDir = rootDir
end

function ModsLibPkgManager:UploadConfirm(uuid, isPublished)
  GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
  local modData = ModMgr:findModFromLibrary(uuid)
  local fileName = modData:getModDirTolua()
  local transData = {uuid = uuid, resType = PLUGIN_PACKAGE_TYPE}
  GetInst("ResourceService"):ReqPreUploadCdnUrlForPluginPackage(fileName, transData, function(error, data)
    if error == PluginPackageErrorCode.OK and isPublished then
      MessageBox(31, GetS(33190), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          GetInst("ResourceService"):UpdatePluginPackageShopItemResource(data.uuid)
        end
      end, nil, nil, nil, true)
    end
  end)
end
