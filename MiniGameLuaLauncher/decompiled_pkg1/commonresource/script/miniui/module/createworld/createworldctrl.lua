local CreateWorldCtrl = Class("CreateWorldCtrl", ClassList.UIBaseCtrl)
local defaultMapModUuid
local OpenSpecialType = false

function CreateWorldCtrl:Create(param)
  return ClassList.CreateWorldCtrl.new(param)
end

function CreateWorldCtrl:Init(param)
  self.super:Init(param)
  self.define = {
    [1] = {
      StringId = 3005,
      DescID = 461,
      Icon = "ui://CreateWorld/Images/img_card_adventure",
      Value = 1,
      DefaultMapName = AccountManager:getNickName() .. GetS(59),
      Difficulty = {
        {
          StringId = 6311,
          Value = 0,
          DescId = 6573
        },
        {
          StringId = 6312,
          Value = 2,
          DescId = 6574
        },
        {
          StringId = 6572,
          Value = 6,
          DescId = 6575
        }
      },
      Terrain = {
        {
          StringId = 6313,
          Value = 1,
          DescId = 6576
        },
        {
          StringId = 6315,
          Value = 0,
          DescId = 6577
        },
        {
          StringId = 4544,
          Value = 1,
          DescId = 9095
        }
      },
      FlatTerrain = {
        {StringId = 1144, Value = 10},
        {StringId = 1145, Value = 11},
        {StringId = 1146, Value = 0}
      },
      SubDifficulty = {
        {StringId = 86054, Value = 7},
        {StringId = 86055, Value = 0}
      }
    },
    [2] = {
      StringId = 3006,
      DescID = 462,
      Icon = "ui://CreateWorld/Images/img_card_create",
      Value = 2,
      DefaultMapName = AccountManager:getNickName() .. GetS(60),
      Terrain = {
        {
          StringId = 6313,
          Value = 1,
          DescId = 6576
        },
        {
          StringId = 6315,
          Value = 0,
          DescId = 6577
        }
      },
      FlatTerrain = {
        {StringId = 1144, Value = 10},
        {StringId = 1145, Value = 11},
        {StringId = 1146, Value = 0},
        {StringId = 1154, Value = 12}
      }
    },
    [3] = {
      StringId = 300361,
      DescID = 301329,
      Icon = "ui://CreateWorld/Images/img_card_develop",
      Value = 4,
      DefaultMapName = AccountManager:getNickName() .. GetS(674)
    },
    [4] = {
      Value = 4,
      DefaultMapName = AccountManager:getNickName() .. GetS(674),
      LandformsSetSid = {
        {StringId = 687, Value = BIOME_PLAINS},
        {StringId = 688, Value = BIOME_DESERT},
        {StringId = 689, Value = BIOME_FOREST},
        {StringId = 730, Value = BIOME_SWAMPLAND},
        {StringId = 691, Value = BIOME_OCEAN},
        {StringId = 692, Value = BIOME_EXTREMEHILLS},
        {StringId = 693, Value = BIOME_TAIGA},
        {StringId = 694, Value = BIOME_JUNGLE},
        {StringId = 1243, Value = BIOME_BASIN},
        {StringId = 2075, Value = BIOME_RAINFOREST},
        {StringId = 86005, Value = BIOME_AIR_PLAINS},
        {StringId = 690, Value = BIOME_ICE_PLAINS}
      },
      MosterSetSid = {
        {StringId = 696, Value = 2},
        {StringId = 697, Value = 1}
      },
      Terrain = {
        {StringId = 682, Value = 1},
        {StringId = 683, Value = 0},
        {StringId = 684, Value = 4},
        {StringId = 4544, Value = 5},
        {StringId = 3444, Value = 13}
      },
      FlatTerrain = {
        {StringId = 1144, Value = 10},
        {StringId = 1145, Value = 11},
        {StringId = 1146, Value = 0},
        {StringId = 1154, Value = 12}
      }
    }
  }
  if not OpenSpecialType then
    table.remove(self.define[4].Terrain, 5)
  end
  self.touchTime = nil
end

function CreateWorldCtrl:Start()
  self.super:Start()
  self.model:InitData()
  self:RegisterEvents()
  self.view:InitView(self, self.model)
end

function CreateWorldCtrl:RegisterEvents()
  self:UnregisterEvents()
  self.eventHandlers = {
    {},
    {},
    {},
    {}
  }
  for i = 1, 4 do
    if i ~= 3 then
      if self.view.widgets.ParamFrame[i].DifficultyList then
        GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[i].DifficultyList, "GList.itemRenderer", function(comp, idx, obj)
          local data = self.define[i].Difficulty[idx + 1]
          self:RenderItem(data, idx, obj)
        end)
      end
      if self.view.widgets.ParamFrame[i].TerrainList then
        GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[i].TerrainList, "GList.itemRenderer", function(comp, idx, obj)
          local data = self.define[i].Terrain[idx + 1]
          self:RenderItem(data, idx, obj)
        end)
      end
      if self.view.widgets.ParamFrame[i].FlatTerrainList then
        GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[i].FlatTerrainList, "GList.itemRenderer", function(comp, idx, obj)
          local data = self.define[i].FlatTerrain[idx + 1]
          self:RenderItem(data, idx, obj)
        end)
      end
      if i <= 2 and self.view.widgets.ParamFrame[i].SubDifficultyList then
        GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[i].SubDifficultyList, "GList.itemRenderer", function(comp, idx, obj)
          local data = self.define[i].SubDifficulty[idx + 1]
          self:RenderItem(data, idx, obj)
        end)
      end
    end
  end
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[3].tablist, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderDevTab(idx, obj)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[3].maplist, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderDevMap(idx, obj)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[4].LandformsList, "GList.itemRenderer", function(comp, idx, obj)
    local data = self.define[4].LandformsSetSid[idx + 1]
    self:RenderItem(data, idx, obj)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.ParamFrame[4].MonsterList, "GList.itemRenderer", function(comp, idx, obj)
    local data = self.define[4].MosterSetSid[idx + 1]
    self:RenderItem(data, idx, obj)
  end)
  self.eventHandlers.mainnode = {}
  for i = 1, 3 do
    self.eventHandlers.mainnode[i] = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainnode[i], UIEventType_Click, function(obj, context)
      self:CreateWorldModeSelectBtnTemplate_OnClick(obj, context)
    end, true)
  end
  for i = 1, 4 do
    if self.view.widgets.ParamFrame[i].CreateMapBtn then
      self.eventHandlers[i].CreateMapBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].CreateMapBtn, UIEventType_Click, function(obj, context)
        if self.CreateMapBtn_OnClick then
          self:CreateMapBtn_OnClick(obj, context)
        end
      end, true)
    end
    if i ~= 3 then
      if self.view.widgets.ParamFrame[i].TerrainList then
        self.eventHandlers[i].TerrainList = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].TerrainList, UIEventType_ClickItem, function(obj, context)
          if self.OnTerrain_OnClick then
            self:OnTerrain_OnClick(obj, context)
          end
        end)
      end
      if self.view.widgets.ParamFrame[i].FlatTerrainList then
        self.eventHandlers[i].FlatTerrainList = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].FlatTerrainList, UIEventType_ClickItem, function(obj, context)
          if self.OnFlatTerrainItem_OnClick then
            self:OnFlatTerrainItem_OnClick(obj, context)
          end
        end)
      end
      if self.view.widgets.ParamFrame[i].Seedswitch then
        self.eventHandlers[i].Seedswitch = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].Seedswitch, UIEventType_Changed, function(obj, context)
          self:CreateWorldFrameSwitchBtn_OnClick(obj, context)
        end, true)
      end
      if self.view.widgets.ParamFrame[i].PhysicsSwitch then
        self.eventHandlers[i].PhysicsSwitch = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].PhysicsSwitch, UIEventType_Changed, function(obj, context)
          self:AdvancedPhysicsSwitchBtn_OnClick(obj, context)
        end, true)
      end
      if self.view.widgets.ParamFrame[i].TerrainEdit then
        self.eventHandlers[i].TerrainEdit = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].TerrainEdit, UIEventType_Click, function(obj, context)
          if self.OnTerrainEdit_OnClick then
            self:OnTerrainEdit_OnClick(obj, context)
          end
        end, true)
      end
      if self.view.widgets.ParamFrame[i].NameEdit then
        self.eventHandlers[i].NameEdit = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].NameEdit, UIEventType_LostFocus, function(obj, context)
          if self.OnNameEdit_LostFocus then
            self:OnNameEdit_LostFocus(obj, context)
          end
        end, true)
      end
      if self.view.widgets.ParamFrame[i].SeedEditInput then
        self.eventHandlers[i].SeedEditInput = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].SeedEditInput, UIEventType_LostFocus, function(obj, context)
          if self.OnSeedEdit_LostFocus then
            self:OnSeedEdit_LostFocus(obj, context)
          end
        end, true)
      end
      if self.view.widgets.ParamFrame[i].ChooseModBtn then
        self.eventHandlers[i].ChooseModBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[i].ChooseModBtn, UIEventType_Click, function(obj, context)
          if self.OnChooseModBtn_OnClick then
            self:OnChooseModBtn_OnClick(obj, context)
          end
        end, true)
      end
    end
  end
  self.eventHandlers[1].DifficultyList = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[1].DifficultyList, UIEventType_ClickItem, function(obj, context)
    if self.OnDifficultyItem_OnClick then
      self:OnDifficultyItem_OnClick(obj, context)
    end
  end)
  self.eventHandlers[1].SubDifficultyList = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[1].SubDifficultyList, UIEventType_ClickItem, function(obj, context)
    if self.OnSubDifficultyItem_OnClick then
      self:OnSubDifficultyItem_OnClick(obj, context)
    end
  end)
  self.eventHandlers[3].tablist = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[3].tablist, UIEventType_ClickItem, function(obj, context)
    if self.OnDevTabItem_OnClick then
      self:OnDevTabItem_OnClick(obj, context)
    end
  end)
  self.eventHandlers[3].maplist = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[3].maplist, UIEventType_ClickItem, function(obj, context)
    if self.OnDevMapItem_OnClick then
      self:OnDevMapItem_OnClick(obj, context)
    end
  end)
  self.eventHandlers[4].LandformsList = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[4].LandformsList, UIEventType_ClickItem, function(obj, context)
    if self.OnLandformsListItem_OnClick then
      self:OnLandformsListItem_OnClick(obj, context)
    end
  end)
  self.eventHandlers[4].MonsterList = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[4].MonsterList, UIEventType_ClickItem, function(obj, context)
    if self.OnMonsterListItem_OnClick then
      self:OnMonsterListItem_OnClick(obj, context)
    end
  end)
  self.eventHandlers.CloseBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CloseBtn, UIEventType_Click, function(obj, context)
    self:OnCloseBtn_OnClick()
  end, true)
  self.eventHandlers.RevertBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RevertBtn, UIEventType_Click, function(obj, context)
    self.model:InitCreateWorldData(3)
    self.view:SetCurDisplayInterface(4)
  end, true)
  self.eventHandlers[1].GuideSwitch = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[1].GuideSwitch, UIEventType_Changed, function(obj, context)
    self:CreateWorldFrameForceGudieSwitchBtn_OnClick(obj, context)
  end, true)
  self.eventHandlers[1].CopyDefaultMod = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[1].CopyDefaultMod, UIEventType_Changed, function(obj, context)
    local state = obj:isSelected()
    self.model:SetSurCopyMod(state)
  end, true)
  self.eventHandlers[1].plugintipsbtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[1].plugintipsbtn, UIEventType_Click, function(obj, context)
    ShowGameTips(GetS(9055))
  end, true)
  self.eventHandlers[3].olddev = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[3].olddev, UIEventType_Click, function(obj, context)
    self.model:InitCreateWorldData(3)
    self.view:SetCurDisplayInterface(4)
    self.view.widgets.ParamFrame[4].UGCCtrl:setSelectedIndex(0)
    self.view:RefreshMonsterDefaultSet(1)
    self.view:RefreshLandformset()
    self:StandReportEvent({event = "view"})
  end, true)
  if self.view.widgets.ParamFrame[4].longEdit then
    self.eventHandlers[4].longEdit = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[4].longEdit, UIEventType_LostFocus, function(obj, context)
      if self.OnMapSizeInput_LostFocus then
        self:OnMapSizeInput_LostFocus(obj, context)
      end
    end, true)
  end
  if self.view.widgets.ParamFrame[4].widthEdit then
    self.eventHandlers[4].widthEdit = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ParamFrame[4].widthEdit, UIEventType_LostFocus, function(obj, context)
      if self.OnMapSizeInput_LostFocus then
        self:OnMapSizeInput_LostFocus(obj, context)
      end
    end, true)
  end
end

function CreateWorldCtrl:UnregisterEvents()
  self.eventHandlers = self.eventHandlers or {}
  for k, v in pairs(self.eventHandlers) do
    if type(v) == "string" then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets[k], v)
    elseif type(v) == "table" then
      if k ~= "mainnode" then
        for k1, v1 in pairs(v) do
          GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ParamFrame[k][k1], v1)
        end
      else
        for k1, v1 in pairs(v) do
          GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.mainnode[k1], v1)
        end
      end
    end
  end
  self.eventHandlers = {}
end

function CreateWorldCtrl:Refresh()
  self.super:Refresh()
  self.model:InitCreateWorldData()
  local id = 0
  self.model:SetCurModel(id)
  self.view:SetCurDisplayInterface(id)
  self.view:InitMainNode()
  self:StandReportEvent({event = "view"})
  local isForceGuide = getkv("isOpenForceGuide") or 1
  GetInst("ForceGuideStepControl"):SetOpenForceGuide(isForceGuide == 1)
  if not defaultMapModUuid then
    if ModEditorMgr:requestCreateTempMapMod() == true then
      defaultMapModUuid = ModEditorMgr:getCurrentEditModUuid()
    end
    ClearSelectedMods()
    table.insert(MapLoadedMods, defaultMapModUuid)
  end
  self.view:CheckNewbieCreateWorldGuide()
  local incomeParam = self.model:GetIncomingParam()
  if incomeParam and incomeParam.showPage == "adventure" then
    self:ShowPageMode(1)
  end
end

function CreateWorldCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
end

function CreateWorldCtrl:Remove()
  self:Reset()
end

function CreateWorldCtrl:RenderItem(data, idx, obj)
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GButton")
  if data.StringId then
    local title = item:getChild("title")
    if title then
      title:setText(GetS(data.StringId))
    end
  end
  if data.Icon then
    local title = item:getChild("icon")
    if title then
      title:setText(GetS(data.StringId))
    end
  end
  if data.DescID then
    local desc = item:getChild("desc")
    if desc then
      desc:setText(GetS(data.DescID))
    end
  end
  item:setCustomData(idx + 1)
end

function CreateWorldCtrl:RenderDevTab(idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  idx = idx + 1
  local data = self.model.data.tabCfg[idx]
  if data then
    item:setTitle(data.name)
    item:setTitleFontSize(24)
    item:setSelectedIcon("ui://CreateWorld/Images/btn_selection")
    item:setIcon("")
    item:setCustomData(idx)
  end
end

function CreateWorldCtrl:RenderDevMap(idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  idx = idx + 1
  local data = self.model.data.showData[idx]
  if data then
    item:setTitle(data.setName)
    local iconsun = item:getChild("ticon"):getChild("icon")
    if data and data.imgUrl then
      local path = "ui/mobile/texture0/bigtex/" .. data.imgUrl
      iconsun:setURL(path)
    elseif data and data.webUrl then
      local url_list = {
        data.webUrl
      }
      local cache_file_path = mapservice.downloadThumbnailRoot .. trimUrlFile(data.webUrl)
      iconsun:setURL(mapservice.thumbnailDefaultTexture)
      LoadDownloadThumbnail(url_list, cache_file_path, iconsun, nil, nil, nil)
    elseif data and not data.imgUrl and not data.webUrl and data.mapHttpInfo then
      local function DownloadThumbnailCallback(status, errcode, filepath, userdata)
        if not filepath then
          return
        end
        if not status == NewMiniWorksServiceDownloadStatus.downloadSucess then
          return
        end
        local templete = GetInst("UIManager"):GetCtrl("createWorldTemplete")
        if not templete or not templete.view then
          return
        end
        iconsun:setURL(filepath)
      end
      
      GetInst("NewMiniWorksService"):GetMapThumbnail(data.mapHttpInfo, nil, DownloadThumbnailCallback)
    elseif data and not data.imgUrl and not data.webUrl and not data.mapHttpInfo then
      iconsun:setURL("ui/mobile/texture0/bigtex/RandomTerrain.png")
    end
    local setbtn = item:getChild("set")
    if setbtn then
      local setnodebg = item:getChild("setbg")
      local tdata = setbtn:getCustomData()
      if tdata then
        GetInst("MiniUIEventDispatcher"):removeEventListener(setbtn, tdata)
      end
      if data.worldParam ~= 0 then
        local itype = data.worldParam
        setbtn:setVisible(true)
        setnodebg:setVisible(true)
        tdata = GetInst("MiniUIEventDispatcher"):addEventListener(setbtn, UIEventType_Click, function(obj, context)
          context:stopPropagation()
          self.view:SetCurDisplayInterface(4)
          if itype == 1 then
            self.view.widgets.ParamFrame[4].UGCCtrl:setSelectedIndex(0)
          else
            self.view.widgets.ParamFrame[4].UGCCtrl:setSelectedIndex(1)
          end
          self.view:RefreshMonsterDefaultSet(itype)
          self.view:RefreshLandformset()
        end, true)
        if tdata then
          setbtn:setCustomData(tdata)
        end
      else
        setbtn:setVisible(false)
        setnodebg:setVisible(false)
        setbtn:setCustomData(nil)
      end
    end
    item:setCustomData(idx)
  end
end

function CreateWorldCtrl:OnCloseBtn_OnClick(obj, context)
  local incomeParam = self.model:GetIncomingParam()
  if self.view:GetCurViewIndex() == 0 or incomeParam and incomeParam.singleMode then
    if self.view:NeedGuideCreateWorld() then
      return
    end
    self:StandReportEvent({compid = "Close", event = "click"})
    GetInst("MiniUIManager"):CloseUI("CreateWorldAutoGen")
    if CloseNewMiniUICreateWorldCallback then
      CloseNewMiniUICreateWorldCallback()
    end
  elseif self.view:GetCurViewIndex() == 4 then
    self.model:SetCurModel(4)
    self.view:SetCurDisplayInterface(3)
    self.model:SetCreateUgcMapFlag(false)
  else
    self.model:SetCurModel(0)
    self.view:SetCurDisplayInterface(0)
  end
end

function CreateWorldCtrl:CreateMapBtn_OnClick(obj, context)
  if not self:IsArchiveNumValid() then
    return
  end
  if self.touchTime and os.time() - self.touchTime <= 1 then
    return
  end
  self.touchTime = os.time()
  self:StandReportEvent({compid = "Startgame", event = "click"})
  if self.view:GetCurViewIndex() == 1 or self.view:GetCurViewIndex() == 2 then
    self:CreateWorldFrameStartBtn_OnClick()
  elseif self.view:GetCurViewIndex() == 4 then
    if not self.model:GetCreateUgcMapFlag() then
      self:CreateWorldRuleFrameCreateBtn_OnClick()
    else
      self:CreateWorldRuleFrameCreateNewUGCBtn_OnClick()
    end
  else
    self:CreateUGCTempleteMap()
  end
end

function CreateWorldCtrl:CreateWorldModeSelectBtnTemplate_OnClick(obj, context)
  local item = obj
  local id = item:getCustomData()
  self:ShowPageMode(id)
end

function CreateWorldCtrl:ShowPageMode(id)
  if 0 < id then
    if id == 3 and self.view:NeedGuideCreateWorld() then
      return
    end
    if 0 < id and id < 4 then
      local cids = {
        [1] = "Adventure",
        [2] = "Create",
        [3] = "Expertcreate"
      }
      self:StandReportEvent({
        compid = cids[id],
        event = "click"
      })
    end
    self.model:SetCurModel(id)
    if id == 3 then
      self.model:SetCurModel(4)
    end
    self.model:InitCreateWorldData(id)
    self.view:SetCurDisplayInterface(id)
    self:CheckGuideCreateModeTerrain()
    self:StandReportEvent({event = "view"})
  end
  if isAbroadEvn() then
    if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
      local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
      if curGuideData and curGuideData.meta.type == "survivalguide" then
        local tb = {}
        tb.standby1 = curGuideData.meta.type
        local guideReport = GetInst("GuideReport")
        tb.standby2 = curGuideData.stepIndex
        guideReport:ReportData("Next", "click", tb)
      end
    end
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.SingleCreateWorld
    })
  end
end

function CreateWorldCtrl:OnDifficultyItem_OnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local btnID = item:getCustomData()
  self.model:SetDifficulty(btnID)
  self.view:InitParamDifficulty()
  self.view:InitParamTerrain()
  self.view:CheckParamContrl()
end

function CreateWorldCtrl:OnSubDifficultyItem_OnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local btnID = item:getCustomData()
  self.model:SetSubDifficulty(btnID)
  self.view:InitParamDifficulty()
  self.view:InitParamTerrain()
  self.view:CheckParamContrl()
end

function CreateWorldCtrl:OnTerrain_OnClick(obj, context)
  if self:CheckGuideCreateModeTerrain() then
    return
  end
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local btnID = item:getCustomData()
  self.model:SetTerrain(btnID)
  self.view:CheckParamContrl()
  if self.view:GetCurViewIndex() == 4 then
    self.view:RefreshLandformset()
  end
  if OpenSpecialType and btnID == 5 then
    self.model:SetSpecialType(6)
  end
end

function CreateWorldCtrl:OnFlatTerrainItem_OnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local btnID = item:getCustomData()
  self.model:SetFlatTerrain(btnID)
end

function CreateWorldCtrl:OnLandformsListItem_OnClick(obj, context)
  local curmodel = self.model:GetTerrain()
  if curmodel == 1 or curmodel == 4 then
    local hasselect = false
    local icount = self.view.widgets.ParamFrame[4].LandformsList:getNumItems()
    for i = 1, icount do
      local item = self.view.widgets.ParamFrame[4].LandformsList:getChildAt(i - 1)
      if item then
        local state = item:isSelected()
        if state then
          hasselect = true
          break
        end
      end
    end
    if not hasselect then
      local item = tolua.cast(context:getData(), "miniui.GObject")
      local btnID = item:getCustomData()
      self.view.widgets.ParamFrame[4].LandformsList:setSelectedIndex(btnID - 1)
      ShowGameTips(GetS(740))
    end
  elseif curmodel == 2 then
    ShowGameTips(GetS(698))
    self.view.widgets.ParamFrame[4].LandformsList:setSelectedIndex(-1)
    return
  else
    local item = tolua.cast(context:getData(), "miniui.GObject")
    local btnID = item:getCustomData()
    if btnID == 3 then
      ShowGameTips(GetS(740))
    else
      ShowGameTips(GetS(698))
    end
    self.view.widgets.ParamFrame[4].LandformsList:setSelectedIndex(2)
    return
  end
  self:RefDevMapLandforms()
end

function CreateWorldCtrl:OnMonsterListItem_OnClick(obj, context)
  self:RefDevMapMonsters()
end

function CreateWorldCtrl:RefDevMapLandforms()
  local landformsBit = 0
  if self.model:GetTerrain() ~= 2 then
    local icount = self.view.widgets.ParamFrame[4].LandformsList:getNumItems()
    for i = 1, icount do
      local item = self.view.widgets.ParamFrame[4].LandformsList:getChildAt(i - 1)
      if item then
        local state = item:isSelected()
        if not state then
          local ix = item:getCustomData()
          local value = self.define[4].LandformsSetSid[ix].Value
          landformsBit = landformsBit + 2 ^ value
        end
      end
    end
  end
  self.model:SetLandformsBit(landformsBit)
end

function CreateWorldCtrl:RefDevMapMonsters()
  local monBit = 0
  local icount = self.view.widgets.ParamFrame[4].MonsterList:getNumItems()
  for i = 1, icount do
    local item = self.view.widgets.ParamFrame[4].MonsterList:getChildAt(i - 1)
    if item then
      local state = item:isSelected()
      local ix = item:getCustomData()
      local value = self.define[4].MosterSetSid[ix].Value
      if not state then
        monBit = monBit + value
      end
    end
  end
  self.model:SetMonsterBit(monBit)
end

function CreateWorldCtrl:CreateWorldFrameSwitchBtn_OnClick(obj, context)
  local state = obj:isSelected()
  self.model:SetSeed(state)
  self.view:CheckParamContrl()
  self.view:ResetSeedEdit()
end

function CreateWorldCtrl:AdvancedPhysicsSwitchBtn_OnClick(obj, context)
  local state = obj:isSelected()
  self:SetAdvancedPhysics(state)
  _G.physx_config.enable = state
end

function CreateWorldCtrl:CreateWorldFrameForceGudieSwitchBtn_OnClick(obj, context)
  local state = obj:isSelected()
  GetInst("ForceGuideStepControl"):SetOpenForceGuide(state, true)
end

function CreateWorldCtrl:OnTerrainEdit_OnClick(obj, context)
  local curmodel = self.model:GetCurModel() == 0 and 0 or 4
  if not GetInst("MiniUIManager"):IsShown("TerrainEditAutoGen") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_terrainedit"
    })
    GetInst("MiniUIManager"):OpenUI("TerrainEditMainFrame", "miniui/miniworld/ugc_terrainedit", "TerrainEditAutoGen", {curtype = curmodel})
  end
end

function CreateWorldCtrl:OnNameEdit_LostFocus(obj, context)
  local worldName = obj:getText()
  if not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
    obj:setText("")
    self.model:SetMapName("")
  end
  if CheckFilterString(worldName) then
    obj:setText("")
    self.model:SetMapName("")
  else
    self.model:SetMapName(worldName)
  end
end

function CreateWorldCtrl:OnSeedEdit_LostFocus(obj, context)
  local seedcode = obj:getText()
  self.model:SetSeedCode(seedcode)
end

function CreateWorldCtrl:OnMapSizeInput_LostFocus(obj, context)
  local long = self.view.widgets.ParamFrame[4].longEdit:getText()
  long = tonumber(long) or 0
  local width = self.view.widgets.ParamFrame[4].widthEdit:getText()
  width = tonumber(width) or 0
  self.model:SetMapSize(long, width)
end

function CreateWorldCtrl:OnChooseModBtn_OnClick()
  local args = {editmode = 3, uuid = defaultMapModUuid}
  args.isnew = true
  args.enterType = 3
  args.frameLevel = 2260
  
  function args.callback(leavingframe, userdata)
    self:OnEditNewMapModFinished(leavingframe, userdata)
  end
  
  ModsLib_Open(args)
end

function CreateWorldCtrl:OnEditNewMapModFinished(leavingframe, userdata)
  if leavingframe then
    self.view:UpdateMapModInfo(leavingframe.componentCount, leavingframe.modCount)
  else
    self.view:UpdateMapModInfo(0, 0)
  end
end

function CreateWorldCtrl:OnDevTabItem_OnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local btnID = item:getCustomData()
  self.model:SetMode(btnID)
  self.view:ResetModeMapList(btnID)
  self:OnDevTempMapSelect(1)
end

function CreateWorldCtrl:OnDevMapItem_OnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local ix = item:getCustomData()
  self:OnDevTempMapSelect(ix)
end

function CreateWorldCtrl:OnDevTempMapSelect(ix)
  self.model:SetSelectIdx(ix)
  local data = self.model:GetDataByShowIdx(ix)
  if not data then
    return
  end
  self.model:InitCreateWorldData(3)
  self.model:SetCreateUgcMapFlag(true)
  if data.mapHttpInfo then
    self.model:SetCurrentMapInfo(data.mapHttpInfo)
  else
    self.model:SetCurrentMapInfo(nil)
  end
  local worldParam = data.worldParam
  if worldParam and worldParam ~= 0 then
    if 2 <= worldParam and worldParam <= 5 then
      self.model:SetTerrain(2)
      self.model:SetFlatTerrain(worldParam - 1)
    elseif worldParam == 6 then
      self.model:SetTerrain(3)
    else
      self.model:SetTerrain(1)
    end
    self.view:InitParamLandformsSet()
    self.view:InitParamMonster()
    self:RefDevMapLandforms()
    self.view:RefreshMonsterDefaultSet(worldParam)
    self:RefDevMapMonsters()
  end
  self:StopDownloadTimer()
end

function CreateWorldCtrl:CreateWorldFinish()
  if NewbieGuideManager then
    if self.model:GetCurModel() == 2 and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_ARCHIVE_CREATEWORLD) and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_HOMEPAGE_HALL) and GetInst("ForceGuideCreateStepControl") then
      GetInst("ForceGuideCreateStepControl"):SetNeedForceGuideCreate(true)
    end
    NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_ARCHIVE_CHOSEMODEL, true)
    NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_ARCHIVE_CHOSEMODEL)
  end
  GetInst("MiniUIManager"):CloseUI("ArchiveLobbyMainAutoGen")
  HideLobby()
  GetInst("MiniUIManager"):CloseUI("CreateWorldAutoGen")
end

function CreateWorldCtrl:CJSJ_CheateWorld(callback, userData)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local worldType, terraitType
  local needCopyMod = false
  local worldName = self.model:GetMapName()
  local seedName = self.model:GetSeed() and self.model:GetSeedCode() or ""
  local StandMapCreate = self:GetStandReportCreateMapData()
  local StandGameStart = self:GetStandReportEnterMapData()
  if 1 == self.model:GetCurModel() then
    if isAbroadEvn() then
      local guide_condition = GetInst("GuideCondition")
      local guide_config = GetInst("GuideConfig")
      if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
        guide_condition:SetCreateSurvivalTimes()
      end
    end
    worldType = self.define[1].Difficulty[self.model:GetDifficulty()].Value
    terraitType = self.define[1].Terrain[self.model:GetTerrain()].Value
    if worldType == 0 then
      worldType = self.define[1].SubDifficulty[self.model:GetSubDifficulty()].Value
    end
    if terraitType == 0 then
      terraitType = self.define[1].FlatTerrain[self.model:GetFlatTerrain()].Value
      seedName = ""
    end
    if self.model:GetDifficulty() == 3 then
      local modUUids = GetSelectedModTable()
      for i = 1, #modUUids do
        local uuid = modUUids[i]
        ModMgr:markForAddMod(uuid)
      end
    end
  elseif 2 == self.model:GetCurModel() then
    worldType = 1
    terraitType = self.define[2].Terrain[self.model:GetTerrain()].Value
    if terraitType == 0 then
      terraitType = self.define[2].FlatTerrain[self.model:GetFlatTerrain()].Value
      seedName = ""
    end
  end
  if worldType == 6 and self.model:GetSurCopyMod() then
    needCopyMod = true
  end
  print("requestCreateWorld param: ", worldType, worldName, terraitType, seedName, AccountManager:getRoleModel())
  local newworldid = 0
  if isAbroadEvn() then
    setSingleRoomRule({
      createType = self.model:GetCurModel()
    })
    self:UinverseSetReportParamsCache({
      compid = "Startgame",
      event = "game_start",
      standby = StandGameStart
    })
    if AccountManager:requestCreateWorld(worldType, worldName, terraitType, seedName, AccountManager:getRoleModel(), 0, 0, 0, 0, needCopyMod) then
      newworldid = AccountManager.getCurWorldId()
    end
  else
    newworldid = AccountManager:requestCreateWorldNotEnter(worldType, worldName, terraitType, seedName, AccountManager:getRoleModel(), 0, 0, 0, 0, needCopyMod)
  end
  if 0 < newworldid then
    StandMapCreate.cid = newworldid
    StandGameStart.cid = StandMapCreate.cid
    self:StandReportEvent({
      compid = "Startgame",
      event = "map_create",
      standby = StandMapCreate
    })
    if isAbroadEvn() then
      self:StandReportEvent({
        compid = "Startgame",
        event = "game_start",
        standby = StandGameStart
      })
    else
      GetInst("lobbyInterface"):CreateP2PSingleRoom(newworldid, {__fromCreateWorld = true}, {
        sid = self.view:NeedGuideCreateWorld() and "3902" or "402",
        cid = 1 == self.model:GetCurModel() and "MINI_CREATEMAP_ADVENTURE" or "MINI_CREATEMAP_CREATE",
        oid = "Startgame",
        trace_id = "game_start"
      })
    end
    if callback then
      callback(true, userData)
    end
    ShowLoadingFrame()
    if not AccountManager:getNoviceGuideState("createworld") then
      AccountManager:setNoviceGuideState("createworld", true)
    end
    if isAbroadEvn() and IsFirstEnterNoviceGuide then
      local id = 0
      for i = AccountManager:getMyWorldList():getNumWorld(), 1, -1 do
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
        if not IsNewbieWorld(worldInfo.worldid) then
          setkv("firstMapId", worldInfo.worldid, "statisticsDataFile")
          id = worldInfo.worldid
          break
        end
      end
      statisticsGameEventNew(962, GetClientInfo():getDeviceID(), 3, id, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
      IsFirstEnterNoviceGuide = false
    end
    local NoviceTaskInterface = GetInst("NoviceTaskInterface")
    if NoviceTaskInterface then
      NoviceTaskInterface:SubmitTaskFinish(4006, 1)
    end
    self:CreateWorldFinish()
  elseif callback then
    callback(false, userData)
  end
end

function CreateWorldCtrl:MinieduRemind_IsIgnoreChanel(list)
  if not list or type(list) ~= "table" then
    return true
  end
  local apiId = GetClientInfo():getApiId()
  for k, v in pairs(list) do
    if v == apiId then
      return false
    end
  end
  return true
end

function CreateWorldCtrl:MinieduRemind_IsOfftime(rtime)
  if not rtime or type(rtime) ~= "number" then
    return false
  end
  local code, login_check_form, off_time = self:MinieduRemind_GetOfftime()
  if code == ErrorCode.OK and off_time and 0 < off_time then
    local curTime = AccountManager:getSvrTime() or os.time()
    local tb = os.date("*t", curTime)
    local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
    local last_on_time = off_time - curT
    if last_on_time < rtime * 60 then
      return true
    end
  end
  return false
end

function CreateWorldCtrl:MinieduRemind_GetOfftime()
  local off_time
  local allow_login_flag = true
  local allow_login_time_flag = true
  local ApiID = LuaInterface:getApiId()
  local login_check_form = {
    is_channel_realname_pass = 0,
    channel_isrealname = 0,
    channel_age = 0,
    is_realname_conf = 1,
    is_realname_pass = 0,
    tips = ns_version and ns_version.limit_rule_login and ns_version.limit_rule_login.tips_msg or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14018\229\178\129\228\187\165\228\184\139\231\154\132\230\156\170\230\136\144\229\185\180\228\186\186\228\187\133\232\131\189\229\156\168\230\179\149\229\174\154\232\138\130\229\129\135\230\151\165\229\146\140\230\175\143\229\145\168\228\186\148\227\128\129\229\145\168\229\133\173\227\128\129\229\145\168\230\151\16520:00 ~ 21:00\231\142\169\230\184\184\230\136\143\227\128\130",
    is_channel_pass = 1
  }
  
  local function get_week_day(wday)
    if wday then
      if 7 == wday then
        return 6
      elseif 6 == wday then
        return 5
      elseif 5 == wday then
        return 4
      elseif 4 == wday then
        return 3
      elseif 3 == wday then
        return 2
      elseif 2 == wday then
        return 1
      elseif 1 == wday then
        return 7
      end
    end
    return 0
  end
  
  local code, info = AccountManager:realname_get_age()
  if code ~= ErrorCode.OK then
    return false
  end
  local age = 0
  if info.status == "authed" then
    age = info.age or 1
  elseif info.status == "not_auth_yet" then
    return false
  end
  if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open then
    if ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule then
      local curTime = AccountManager:getSvrTime() or os.time()
      local tb = os.date("*t", curTime)
      local wday = get_week_day(tonumber(tb.wday))
      local cdate = os.date("%Y-%m-%d", curTime)
      local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
      local limit_rule_list = ns_version.limit_rule_login.limit_rule
      for irule = 1, #limit_rule_list do
        local login_min_age = limit_rule_list[irule]["login_min_age_" .. ApiID]
        if login_min_age and age <= login_min_age then
          login_check_form.tips = limit_rule_list[irule]["login_min_age_" .. ApiID .. "_tips"] or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\179\149\229\190\139\232\167\132\229\174\154\239\188\14014\229\178\129\228\187\165\228\184\139\230\156\170\230\136\144\229\185\180\228\186\186\231\142\169\230\184\184\230\136\143\233\156\128\231\187\143\229\174\182\233\149\191\229\144\140\230\132\143\239\188\140\231\165\157\229\188\128\229\191\131\231\148\159\230\180\187\239\188\140\229\129\165\229\186\183\230\136\144\233\149\191\227\128\130"
          return ErrorCode.FAILED, login_check_form
        end
        if age >= limit_rule_list[irule].age.min and age <= limit_rule_list[irule].age.max then
          allow_login_flag = false
          allow_login_time_flag = false
          for iallow_week_day = 1, #limit_rule_list[irule].allow_week_day do
            if wday == limit_rule_list[irule].allow_week_day[iallow_week_day] then
              allow_login_flag = true
              break
            end
          end
          for iallow_day = 1, #limit_rule_list[irule].allow_day do
            if limit_rule_list[irule].allow_day[iallow_day] == cdate then
              allow_login_flag = true
              break
            end
          end
          for inot_allow_day = 1, #limit_rule_list[irule].not_allow_day do
            if limit_rule_list[irule].not_allow_day[inot_allow_day] == cdate then
              allow_login_flag = false
              break
            end
          end
          if true == allow_login_flag then
            for iallow_time = 1, #limit_rule_list[irule].allow_time do
              local allow_time_list = limit_rule_list[irule].allow_time[iallow_time]
              local minT = string.sub(allow_time_list.min, 1, 2) * 3600 + string.sub(allow_time_list.min, 4, 5) * 60
              local maxT = string.sub(allow_time_list.max, 1, 2) * 3600 + string.sub(allow_time_list.max, 4, 5) * 60
              if curT >= minT and curT <= maxT then
                allow_login_time_flag = true
                off_time = maxT
              end
            end
          end
          break
        else
          allow_login_flag = true
          allow_login_time_flag = true
        end
      end
    end
    if allow_login_flag == true and allow_login_time_flag == true then
      login_check_form.is_realname_pass = 0
      login_check_form.is_channel_realname_pass = 1
      return ErrorCode.OK, login_check_form, off_time
    else
      return ErrorCode.FAILED, login_check_form
    end
  else
    login_check_form.is_realname_pass = 1
    return ErrorCode.OK, login_check_form, off_time
  end
end

function CreateWorldCtrl:MinieduRemind_OnStartClick(enterGameCb)
  local function goMinieduCb(linksData)
    local url = linksData.link_phone
    
    if GetClientInfo():isPC() then
      url = linksData.link_windows
    end
    open_http_link(url)
  end
  
  local isRemindTime = false
  local rtime = 0
  local msg = ""
  local linksData
  if ns_version and ns_version.miniedu_remindcfg then
    local isOpenWindow = ns_version.miniedu_remindcfg.openwindow == 1
    rtime = ns_version.miniedu_remindcfg.remain_time
    msg = ns_version.miniedu_remindcfg.msg_content
    linksData = ns_version.miniedu_remindcfg.links_data
    if isOpenWindow then
      local isIgnoreChannel = self:MinieduRemind_IsIgnoreChanel(ns_version.miniedu_remindcfg.ignore_channel)
      if isIgnoreChannel then
        isRemindTime = self:MinieduRemind_IsOfftime(rtime)
      end
    end
  end
  local gameMode = 0
  if self.model:GetCurModel() == 2 then
    gameMode = 1
  elseif CurNewWorldType == 4 then
    gameMode = 2
  end
  local isRemindgameMode = gameMode == 1 or gameMode == 2
  if isRemindgameMode and isRemindTime then
    MessageBox(66, msg, function(btn)
      if btn == "left" then
        if enterGameCb then
          enterGameCb()
        end
      else
        goMinieduCb(linksData)
      end
    end)
  elseif enterGameCb then
    enterGameCb()
  end
end

function CreateWorldCtrl:CreateWorldFrameStartBtn_OnClick()
  if CreateMapGuideStep == 3 then
    CreateMapGuideStep = 4
    CreateMapGuide()
  end
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:GetOpenForceGuide() and 1 == self.model:GetCurModel() and self.model:GetDifficulty() == 1 then
    guideControl:SetNeedForceGuide(true)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/Novice_guidance"
    })
    GetInst("MiniUIManager"):OpenUI("GuidenMain", "miniui/miniworld/adventure", "GuidenMainAutoGen", {})
    guideControl:ReportCheckpointEvent(1, 1)
  else
    self:__CreateWorldFrameStartBtn_OnClick()
  end
end

function CreateWorldCtrl:__CreateWorldFrameStartBtn_OnClick(callback, userData)
  local function enterGameCb()
    self:CJSJ_CheateWorld()
  end
  
  self:MinieduRemind_OnStartClick(enterGameCb)
end

function CreateWorldCtrl:CreateWorldRuleFrameCreateBtn_OnClick(noClick, callback)
  self.model:SetCreateUgcMapFlag(false)
  
  local function enterGameCb()
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local worldName = self.model:GetMapName()
    local long, width = self.model:GetMapSize()
    local landformsBit = self.model:GetLandformsBit()
    local monBit = self.model:GetMonsterBit()
    if OpenSpecialType then
      if 2 == self.model:GetSpecialType() then
        worldName = "\229\174\182\229\155\173\229\174\154\229\136\182\229\156\176\229\155\190"
      else
        worldName = "\230\136\145\231\154\132\229\174\182\229\155\173"
      end
      long = 9
      width = 11
    end
    local modUUids = GetSelectedModTable()
    for i = 1, #modUUids do
      local uuid = modUUids[i]
      ModMgr:markForAddMod(uuid)
    end
    local mapSeed = self.model:GetSeed() and self.model:GetSeedCode() or ""
    if mapSeed ~= "" and self.model:GetTerrain() == 2 then
      mapSeed = ""
    end
    local m_WorldTerrainType = self.define[4].Terrain[self.model:GetTerrain()].Value
    if m_WorldTerrainType == 5 then
      m_WorldTerrainType = 1
    end
    if self.model:GetTerrain() == 2 then
      m_WorldTerrainType = self.define[4].FlatTerrain[self.model:GetFlatTerrain()].Value
    end
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
      cInterface:EnterGameCloseCreationCenterFrames()
    end
    local StandMapCreate = self:GetStandReportCreateMapData()
    local StandGameStart = self:GetStandReportEnterMapData()
    if not isAbroadEvn() then
      self:StandReportEvent({
        compid = "Startgame",
        event = "game_start",
        standby = StandGameStart
      })
    end
    self:UinverseSetReportParamsCache({
      compid = "Startgame",
      event = "game_start",
      standby = StandGameStart
    })
    if AccountManager:requestCreateWorld(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit, false, self.model:GetSpecialType(), 0) then
      StandMapCreate.cid = AccountManager.getCurWorldId()
      StandGameStart.cid = StandMapCreate.cid
      self:StandReportEvent({
        compid = "Startgame",
        event = "map_create",
        standby = StandMapCreate
      })
      if isAbroadEvn() then
        self:StandReportEvent({
          compid = "Startgame",
          event = "game_start",
          standby = StandGameStart
        })
      end
      if not AccountManager:getNoviceGuideState("createworld") then
        AccountManager:setNoviceGuideState("createworld", true)
      end
      ShowLoadingFrame()
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc and (wdesc.worldtype == 4 or wdesc.worldtype == 5) then
        local code = AccountManager:dev_developer_info(AccountManager:getUin())
        if code == ErrorCode.OK then
          AccountManager:syncWorldDesc(wdesc.worldid, 2)
        end
        if SetCurEnteredParams then
          SetCurEnteredParams(wdesc.worldid, "startgame_page", "newworld_pop", "play")
        end
      end
      if callback then
        callback(true)
      end
      self:CreateWorldFinish()
    elseif callback then
      callback(false)
    end
    if isAbroadEvn() then
      GetInst("MiniUIManager"):CloseUI("MapArchiveListAutoGen")
    end
  end
  
  self:MinieduRemind_OnStartClick(enterGameCb)
end

function CreateWorldCtrl:CreateWorldRuleFrameCreateNewUGCBtn_OnClick()
  self.model:SetCreateUgcMapFlag(true)
  
  local function enterGameCb()
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local worldName = self.model:GetMapName() .. "(" .. GetS(26082) .. ")"
    local long, width = self.model:GetMapSize()
    local landformsBit = self.model:GetLandformsBit()
    local monBit = self.model:GetMonsterBit()
    local modUUids = GetSelectedModTable()
    for i = 1, #modUUids do
      local uuid = modUUids[i]
      ModMgr:markForAddMod(uuid)
    end
    local mapSeed = self.model:GetSeed() and self.model:GetSeedCode() or ""
    if mapSeed ~= "" and self.model:GetTerrain() == 2 then
      mapSeed = ""
    end
    local m_WorldTerrainType = self.define[4].Terrain[self.model:GetTerrain()].Value
    if m_WorldTerrainType == 5 then
      m_WorldTerrainType = 1
    end
    if self.model:GetTerrain() == 2 then
      m_WorldTerrainType = self.define[4].FlatTerrain[self.model:GetFlatTerrain()].Value
    end
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
      cInterface:EnterGameCloseCreationCenterFrames()
    end
    local StandMapCreate = self:GetStandReportCreateMapData()
    local StandGameStart = self:GetStandReportEnterMapData()
    if not isAbroadEvn() then
      self:StandReportEvent({
        compid = "Startgame",
        event = "game_start",
        standby = StandGameStart
      })
    end
    self:UinverseSetReportParamsCache({
      compid = "Startgame",
      event = "game_start",
      standby = StandGameStart
    })
    if AccountManager:requestCreateWorld(4, worldName, m_WorldTerrainType, mapSeed, AccountManager:getRoleModel(), long, width, landformsBit, monBit, false, self.model:GetSpecialType(), 1) then
      StandMapCreate.cid = AccountManager.getCurWorldId()
      StandGameStart.cid = StandMapCreate.cid
      self:StandReportEvent({
        compid = "Startgame",
        event = "map_create",
        standby = StandMapCreate
      })
      if isAbroadEvn() then
        self:StandReportEvent({
          compid = "Startgame",
          event = "game_start",
          standby = StandGameStart
        })
      end
      if not AccountManager:getNoviceGuideState("createworld") then
        AccountManager:setNoviceGuideState("createworld", true)
      end
      self:CreateWorldFinish()
      ShowLoadingFrame()
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        if type(UGCToolModeUpdateLoadingTexture) == "function" then
          UGCToolModeUpdateLoadingTexture(wdesc)
        end
        if wdesc.worldtype == 4 or wdesc.worldtype == 5 then
          local code = AccountManager:dev_developer_info(AccountManager:getUin())
          if code == ErrorCode.OK then
            AccountManager:syncWorldDesc(wdesc.worldid, 2)
          end
        end
      end
    end
  end
  
  self:MinieduRemind_OnStartClick(enterGameCb)
end

function CreateWorldCtrl:CreateUGCTempleteMap(downloadEnd)
  local data = self.model:GetDataByShowIdx(self.model:GetSelectIdx())
  local mapHttpInfo = data and data.mapHttpInfo
  if not mapHttpInfo then
    if not downloadEnd then
      if data then
        GetInst("UGCCommon"):SetCreateWorldTempleteID(data.templeteId)
        GetInst("UGCCommon"):SetCreateWorldParam(data.worldParam)
      end
      self:CreateWorldRuleFrameCreateNewUGCBtn_OnClick()
    end
    return
  end
  if self.model.data.switch and mapHttpInfo.temptype ~= 3 then
    ShowGameTips("tempType ~= 3")
  end
  if not self:DownloadMap(mapHttpInfo) then
    return
  end
  local worldDesc = self.model:GetWorldDescById(mapHttpInfo.owid)
  if not worldDesc then
    return
  end
  if worldDesc.TempType ~= 3 then
    return
  end
  
  local function RespUseTempMap(wid, wid2, ts, sign)
    if data then
      GetInst("UGCCommon"):SetCreateWorldTempleteID(data.templeteId)
    end
    if not WorldArchiveMgr or not WorldArchiveMgr.requestCreateWorldByDevTemp then
      return
    end
    local mapNewName = data.mapName
    local result = WorldArchiveMgr:requestCreateWorldByDevTemp(wid, wid2, mapNewName, ts, sign)
    if not AccountManager.requestEnterWorld then
      return
    end
    if result == 0 and AccountManager:requestEnterWorld(wid2 or 0) then
      self.model:SetTempMapFlag(true)
      local StandMapCreate = self:GetStandReportCreateMapData()
      local StandGameStart = self:GetStandReportEnterMapData()
      StandMapCreate.cid = wid2
      StandGameStart.cid = StandMapCreate.cid
      self:StandReportEvent({
        compid = "Startgame",
        event = "map_create",
        standby = StandMapCreate
      })
      self:StandReportEvent({
        compid = "Startgame",
        event = "game_start",
        standby = StandGameStart
      })
      GetInst("UIManager"):HideAll()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
      self:CreateWorldFinish()
    end
  end
  
  ReqUseTempMap(worldDesc.fromowid, mapHttpInfo.owid, RespUseTempMap)
end

function CreateWorldCtrl:IsArchiveNumValid()
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    if CanShowNotEnoughArchiveWithOperate(nil) then
      return false
    end
    local text = GetS(10)
    MessageBox(4, text)
    return false
  end
  return true
end

function CreateWorldCtrl:DownloadMap(mapHttpInfo)
  if not self:IsArchiveNumValid() then
    self.model:SetCurrentMapInfo(nil)
    return
  end
  local buttontype = CSOWorld:getDownloadDevTempWorldState(mapHttpInfo, 0, 0, false)
  self:StopDownloadTimer()
  if DOWNBTN_CONTINUE_DOWNLOAD == buttontype then
    CSOWorld:ContinueDownloadMap(mapHttpInfo)
    self:timerForDownloadMap()
  elseif DOWNBTN_PAUSE_DOWNLOAD == buttontype then
    self:timerForDownloadMap()
  elseif DOWNBTN_DOWNLOAD == buttontype then
    CSOWorld:DownloadMap(mapHttpInfo, false, false)
    self:timerForDownloadMap()
  elseif DOWNBTN_ENTERWORLD == buttontype then
    return true
  end
end

function CreateWorldCtrl:timerForDownloadMap()
  ShowNoTransparentLoadLoop()
  threadpool:delay(3, function()
    HideNoTransparentLoadLoop()
  end)
  self.downloadTimer = GetInst("MiniUIScheduler"):regGloabel(function()
    local this = GetInst("MiniUIManager"):GetCtrl("CreateWorld")
    if not this or not this.view.root:isVisible() then
      HideNoTransparentLoadLoop()
      return
    end
    local mapHttpInfo = this.model:GetCurrentMapInfo()
    if not mapHttpInfo then
      HideNoTransparentLoadLoop()
      this:StopDownloadTimer()
      return
    end
    local isStartGameVisible = false
    local buttontype, progress, isWaiting = CSOWorld:getDownloadDevTempWorldState(mapHttpInfo, 0, 0, false)
    if buttontype == DOWNBTN_ENTERWORLD then
      isStartGameVisible = true
      HideNoTransparentLoadLoop()
    else
    end
    this:RefreshBottomBtnVisible(isStartGameVisible, progress)
  end, 0.01, -1, 0, false)
end

function CreateWorldCtrl:RefreshBottomBtnVisible(start, progressVal)
  if start then
    self:StopDownloadTimer()
    self:CreateUGCTempleteMap(true)
  end
end

function CreateWorldCtrl:StopDownloadTimer()
  if self.downloadTimer then
    GetInst("MiniUIScheduler"):unreg(self.downloadTimer)
    self.downloadTimer = nil
  end
end

function CreateWorldCtrl:CheckGuideCreateModeTerrain()
  local index = self.view:GetCurViewIndex()
  local mapNameAni1 = self.view.widgets.ParamFrame[1].mapNameAni
  local mapNameAni2 = self.view.widgets.ParamFrame[2].mapNameAni
  mapNameAni1:setVisible(false)
  mapNameAni2:setVisible(false)
  if self.view:NeedGuideCreateWorld() then
    local guideSwitchBtn = self.view.widgets.ParamFrame[1].GuideSwitch
    guideSwitchBtn:setTouchable(false)
    mapNameAni1:setVisible(true)
    mapNameAni2:setVisible(true)
  end
  if not NewbieGuideManager then
    return false
  end
  if index == 2 and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_ARCHIVE_CREATEWORLD) and not NewbieGuideManager:GetGuideFinishFlag(NewbieGuideManager.GUIDE_HOMEPAGE_HALL) then
    self.view.widgets.ParamFrame[index].TerrainList:setSelectedIndex(1)
    local terrainBtn = self.view.widgets.ParamFrame[index].TerrainList:getChildAt(0)
    local terrainBtn1 = self.view.widgets.ParamFrame[index].FlatTerrainList:getChildAt(1)
    local terrainBtn2 = self.view.widgets.ParamFrame[index].FlatTerrainList:getChildAt(2)
    local terrainBtn3 = self.view.widgets.ParamFrame[index].FlatTerrainList:getChildAt(3)
    terrainBtn:setTouchable(false)
    terrainBtn1:setTouchable(false)
    terrainBtn2:setTouchable(false)
    terrainBtn3:setTouchable(false)
    self.model:SetTerrain(2)
    self.view:CheckParamContrl()
    return true
  end
  return false
end

function CreateWorldCtrl:StandReportEvent(param)
  local cardids = {
    "MINI_CREATEMAP",
    "MINI_CREATEMAP_ADVENTURE",
    "MINI_CREATEMAP_CREATE",
    "MINI_CREATEMAP_EXPERTCREATE",
    "MINI_CREATEMAP_DEVELOPER"
  }
  local index = self.view:GetCurViewIndex() + 1
  local scene_id = self.view:NeedGuideCreateWorld() and "3902" or "402"
  if param.event and param.event == "game_start" then
    GetInst("ReportGameDataManager"):NewGameLoadParam(scene_id, cardids[index], param.compid or "-", param.event or "-")
    if param.standby then
      GetInst("ReportGameDataManager"):SetGameLoadParamStandby1(param.standby.standby1)
      GetInst("ReportGameDataManager"):SetGameLoadParamStandby2(param.standby.standby2)
      GetInst("ReportGameDataManager"):SetCId(param.standby.cid)
    end
  else
    standReportEvent(scene_id, cardids[index], param.compid or "-", param.event or "-", param.standby)
  end
  print("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\230\138\165\230\149\176\230\141\174", scene_id, cardids[index], param.compid or "-", param.event or "-", param.standby)
end

function CreateWorldCtrl:GetStandReportCreateMapData()
  local param = {}
  local standby1 = ""
  if 1 == self.model:GetCurModel() then
    local worldType = self.define[1].Difficulty[self.model:GetDifficulty()].Value
    standby1 = "1#" .. worldType
  elseif 2 == self.model:GetCurModel() then
    standby1 = "2#1"
  elseif self.model:GetCreateUgcMapFlag() then
    standby1 = "3#7"
  else
    standby1 = "3#4"
  end
  param.standby1 = standby1
  local standby2 = ""
  local terrain = self.model:GetTerrain()
  if terrain == 1 then
    if self.model:GetSeed() then
      standby2 = "1#2"
    else
      standby2 = "1#1"
    end
  elseif terrain == 2 then
    local flatterrain = self.model:GetFlatTerrain()
    if flatterrain == 1 then
      standby2 = "2#3"
    elseif flatterrain == 2 then
      standby2 = "2#4"
    elseif flatterrain == 3 then
      standby2 = "2#5"
    else
      standby2 = "2#6"
    end
  elseif terrain == 3 then
    if 1 == self.model:GetCurModel() then
      standby2 = "4#8"
    else
      standby2 = "3#7"
    end
  else
    standby2 = "4#8"
  end
  if self.model:GetTempMapFlag() then
    standby2 = "5#9"
  end
  param.standby2 = standby2
  local standby3 = ""
  if self.model:GetSeed() and self.model:GetSeedCode() and self.model:GetSeedCode() ~= "" then
    standby3 = self.model:GetSeedCode() .. "#"
  else
    standby3 = "-1#"
  end
  if 1 == self.model:GetCurModel() or 2 == self.model:GetCurModel() or self.model:GetTempMapFlag() then
    standby3 = standby3 .. "1#"
    standby3 = standby3 .. "1#"
    standby3 = standby3 .. "0x0"
  else
    local monbit = self.model:GetMonsterBit()
    if monbit == 0 then
      standby3 = standby3 .. "1#1#"
    elseif monbit == 1 then
      standby3 = standby3 .. "0#1#"
    elseif monbit == 2 then
      standby3 = standby3 .. "1#0#"
    else
      standby3 = standby3 .. "0#0#"
    end
    local long, width = self.model:GetMapSize()
    standby3 = standby3 .. long .. "x" .. width
  end
  param.standby3 = standby3
  param.standby4 = "0"
  return param
end

function CreateWorldCtrl:GetStandReportEnterMapData()
  local Param = {ctype = 1}
  local standby2 = ""
  if 1 == self.model:GetCurModel() then
    Param.standby1 = "2#1#1"
    local worldType = self.define[1].Difficulty[self.model:GetDifficulty()].Value
    standby2 = "" .. worldType .. "#"
  elseif 2 == self.model:GetCurModel() then
    Param.standby1 = "1#1#1"
    standby2 = "1#"
  else
    Param.standby1 = "1#1#1"
    if self.model:GetCreateUgcMapFlag() then
      standby2 = "6#"
    else
      standby2 = "7#"
    end
  end
  standby2 = standby2 .. "1#1"
  Param.standby2 = standby2
  return Param
end

function CreateWorldCtrl:UinverseSetReportParamsCache(param)
  local scene_id = "402"
  local cardids = {
    "MINI_CREATEMAP",
    "MINI_CREATEMAP_ADVENTURE",
    "MINI_CREATEMAP_CREATE",
    "MINI_CREATEMAP_EXPERTCREATE",
    "MINI_CREATEMAP_DEVELOPER"
  }
  local index = self.view:GetCurViewIndex() + 1
  local cardId = cardids[index] or "-"
  local compId = param.compid or "-"
  if setReportParamsCache then
    setReportParamsCache(scene_id, cardId, compId, "")
  end
end
