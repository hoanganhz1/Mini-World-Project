local MiniUIRuneMainView = Class("MiniUIRuneMainView")
local instance, staticRegisterKey
local staticData = {
  weaponId = -1,
  runeId = -1,
  materialId = -1,
  sceneId = 1003,
  cardId = "RUNE_DESK",
  compId = "OperateSuccess",
  eventId = "click"
}

local function setStaticData(gridIdx1, gridIdx2, gridIdx3)
  if 0 <= gridIdx1 then
    staticData.weaponId = ClientBackpack:getGridItem(gridIdx1)
  else
    staticData.weaponId = -1
  end
  if 0 <= gridIdx2 then
    staticData.runeId = ClientBackpack:getGridItem(gridIdx2)
  else
    staticData.runeId = -1
  end
  if 0 <= gridIdx3 then
    staticData.materialId = ClientBackpack:getGridItem(gridIdx3)
  else
    staticData.materialId = -1
  end
end

local function onRuneResult(obj, eventName)
  local event = GameEventQue:getCurEvent()
  local result = event.body.runeresult.ret
  local type = event.body.runeresult.type
  local idx = event.body.runeresult.gridindex
  if type ~= 5 and type ~= 6 then
    return
  end
  local param = {}
  local ret, s1, s2, s3 = userTaskReportGetWorldParam2(nil, param)
  local extra_id = tostring(staticData.weaponId)
  local extra_type = tostring(staticData.weaponId)
  local tb = {}
  tb.game_session_id = get_game_session_id() or "nil"
  tb.cid = param.tureWorldId
  tb.ctype = param.ctype
  tb.extra_id = extra_id
  tb.extra_type = extra_type
  tb.standby1 = s1
  tb.standby2 = s2
  tb.standby3 = s3
  tb.standby4 = result < 0 and 0 or 1
  standReportEvent(staticData.sceneId, staticData.cardId, staticData.compId, staticData.eventId, tb)
end

function MiniUIRuneMainView:init(param)
  local blockid = param.fromId
  local itemDef = ItemDefCsv:get(blockid)
  self.dialogTitle:setText(itemDef.Name)
  self:ReinitRuneEffectList()
  self:UpdateInlayEquip()
  local selectItem = self.selectRuneItemDataList[self.curSelectPropsGridIndex]
  if selectItem then
    self:OnShowRuneBox(selectItem.curSelectRuneGridIndex)
  else
    self:OnShowRuneBox(nil)
  end
  self:OnShowMaterialBox(self.curSelectMaterialList)
  self:UpdatePropsItemInfo(self.curSelectPropsGridIndex)
end

local function onShowCallback(selectItemList)
  if instance then
    instance:OnShowMaterialBox(selectItemList)
  end
end

function MiniUIRuneMainView:InitData()
  self.propsDataList = {}
  self.runeDataList = {}
  self.propsItemDatalist = {}
  self.runeItemDataList = {}
  self.selectRuneItemDataList = {}
  self.selectRuneItemDataList[-1] = {curSelectRuneGridIndex = nil, lastSelectRuneGridIndex = nil}
  self.actorRotateAngleDataList = {}
  self.curSelectPropsGridIndex = -1
  self.lastSelectPropsGridIndex = -1
  self.curSelectInlayGridIndex = nil
  self.curSelectInlayItem = nil
  self.lastSelectInlayGridIndex = nil
  self.lastSelectInlayItem = nil
  self.curSelectMaterialList = {}
  self.curSelectMaterialGridIndex = nil
  self.modelEffects = {}
  self.lastMaterialName = nil
  self.weaponView = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0,
    view_radius = 5000,
    start_pos = {x = 0, y = 0},
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      180,
      -1100,
      0,
      0,
      0
    },
    actorPosition = {
      0,
      150,
      -550
    },
    actorRotateAngle = 155,
    actorScale = 1
  }
  self.weaponScaleDef = {
    [11003] = {
      2,
      120,
      110,
      90
    },
    [11004] = {
      2,
      120,
      110,
      90
    },
    [11005] = {
      2,
      150,
      155,
      135
    },
    [11013] = {
      2,
      100,
      110,
      90
    },
    [11014] = {
      2,
      120,
      110,
      90
    },
    [11015] = {
      2,
      150,
      155,
      135
    },
    [11016] = {
      1,
      110,
      125,
      135
    },
    [11023] = {
      2,
      130,
      155,
      90
    },
    [11024] = {
      2,
      130,
      155,
      90
    },
    [11025] = {
      2,
      130,
      155,
      90
    },
    [11033] = {
      1.5,
      110,
      155,
      180
    },
    [11034] = {
      1.5,
      130,
      155,
      180
    },
    [11035] = {
      2,
      100,
      155,
      180
    },
    [11230] = {
      1,
      150,
      155,
      180
    },
    [12003] = {
      2,
      100,
      155,
      90
    },
    [12005] = {
      2,
      100,
      155,
      90
    },
    [12007] = {
      1,
      150,
      155,
      155
    },
    [12009] = {
      1.5,
      130,
      155,
      90
    },
    [12010] = {
      1.5,
      130,
      155,
      90
    },
    [12050] = {
      2,
      150,
      155,
      250
    },
    [12056] = {
      2,
      150,
      155,
      250
    },
    [12061] = {
      2,
      150,
      155,
      250
    },
    [12063] = {
      1,
      130,
      155,
      135
    },
    [12211] = {
      2,
      130,
      155,
      180
    },
    [12212] = {
      2,
      135,
      155,
      180
    },
    [12213] = {
      2,
      150,
      155,
      180
    },
    [12214] = {
      2,
      130,
      155,
      180
    },
    [12221] = {
      1.7,
      130,
      155,
      180
    },
    [12222] = {
      2,
      130,
      155,
      180
    },
    [12223] = {
      2,
      130,
      155,
      180
    },
    [12224] = {
      2,
      130,
      155,
      180
    },
    [12226] = {
      1,
      130,
      155,
      180
    },
    [12227] = {
      1,
      60,
      155,
      1
    },
    [12228] = {
      1,
      60,
      155,
      180
    },
    [12229] = {
      1,
      60,
      155,
      180
    },
    [12230] = {
      0.7,
      100,
      155,
      180
    },
    [12231] = {
      2,
      130,
      155,
      180
    },
    [12232] = {
      2,
      130,
      155,
      180
    },
    [12233] = {
      2,
      120,
      155,
      180
    },
    [12234] = {
      3,
      130,
      155,
      180
    },
    [12241] = {
      1.3,
      100,
      155,
      180
    },
    [12242] = {
      2,
      120,
      155,
      180
    },
    [12243] = {
      2,
      140,
      155,
      180
    },
    [12244] = {
      2,
      130,
      155,
      180
    },
    [12281] = {
      1,
      150,
      155,
      155
    },
    [12283] = {
      2,
      140,
      155,
      160
    },
    [12288] = {
      1,
      150,
      155,
      155
    },
    [12291] = {
      2,
      150,
      155,
      90
    },
    [12314] = {
      3.5,
      140,
      155,
      360
    },
    [12315] = {
      2,
      130,
      155,
      180
    }
  }
end

function MiniUIRuneMainView:onLoad()
  self:InitData()
  if not self.rootNode then
    return
  end
  self.InlayGridNum = 5
  self.titleNode = self.rootNode:getChild("n1")
  self.closeBtn = self.titleNode:getChild("btn")
  self.contentNode = self.rootNode:getChild("n4")
  self.dialogTitle = self.titleNode:getChild("title")
  if isAbroadEvn() then
    self.openWikiBtn = self.rootNode:getChild("openWiki")
  end
  local leftTitle1 = self.contentNode:getChildByPath("contentArea_left.title")
  leftTitle1:setText(GetS(3128))
  local leftTitle2 = self.contentNode:getChildByPath("contentArea_left2.title")
  leftTitle2:setText(GetS(2096))
  local rightTitle = self.contentNode:getChildByPath("contentArea_right.title")
  rightTitle:setText(GetS(436))
  self.propsList = self.contentNode:getChild("list_props")
  self.runeList = self.contentNode:getChild("list_materials_3")
  self.activationBtn = self.contentNode:getChild("n60")
  local activationText = self.activationBtn:getChild("n70")
  activationText:setText(GetS(2150))
  self.masterRune = self.contentNode:getChild("n61")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.masterRune, UIEventType_Click, function(obj, context)
    self:OnShowRuneBox(nil)
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  self.masterRuneIcon = tolua.cast(self.masterRune:getChild("icon"), "miniui.GLoader")
  self.masterRuneIcon:setVisible(false)
  self.masterRuneNumText = self.masterRune:getChild("text")
  self.masterRuneText = self.contentNode:getChild("n66")
  self.masterRuneText:setText(GetS("2148"))
  self.subMaterial = self.contentNode:getChild("n65")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.subMaterial, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):OpenUI("main_popup_deputy", "miniui/miniworld/compose", "MiniUIMaterialView", {
      OnShowMaterialBoxFn = onShowCallback,
      curSelectPropsGridIndex = self.curSelectPropsGridIndex
    })
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  self.subMaterialNumTxt = self.subMaterial:getChild("text")
  self.subMaterialIcon = self.subMaterial:getChild("icon")
  self.subMaterialIcon:setVisible(false)
  self.subMaterialText = self.contentNode:getChild("n67")
  self.subMaterialText:setText(GetS("2149"))
  self.addIcon = self.contentNode:getChild("n76")
  self.runeEffectTipLogo = self.contentNode:getChild("n64")
  self.runeEffectTip = self.contentNode:getChild("n69")
  self.runeEffectTipLogo:setVisible(false)
  self.runeEffectTip:setVisible(false)
  self.InlayGridList = {}
  self.equipName = self.contentNode:getChild("n70")
  self.equipName:setVisible(false)
  self.model3dview = self.contentNode:getChild("loader3d")
  self.model3dview:setVisible(false)
  self.icon2dview = self.contentNode:getChild("loader2d")
  self.icon2dview:setVisible(false)
  instance = self
  self.EventCount = nil
  self.EventPropCount = nil
  self:RegistEvent()
end

function MiniUIRuneMainView:onShow()
  if isAbroadEvn() and IsOpenWikiBtnShow(WikiConfigEnum.RuneTabel) then
    self.openWikiBtn:setVisible(true)
  end
end

function MiniUIRuneMainView:onRemove()
  GetInst("MiniUIManager"):CloseUI("MiniUIMaterialView")
  self:UnRegistEvent()
end

function MiniUIRuneMainView:UpdateInlayEquip()
  if not RuneSubSystem then
    return
  end
  local bFind = false
  local t_furnaceStuff = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    if RuneSubSystem:isCanBeInlay(CurMainPlayer or nil, grid_index) then
      table.insert(t_furnaceStuff, grid_index)
      if not bFind and grid_index == self.curSelectPropsGridIndex then
        bFind = true
      end
      if not self.selectRuneItemDataList[grid_index] then
        self.selectRuneItemDataList[grid_index] = {curSelectRuneGridIndex = nil, lastSelectRuneGridIndex = nil}
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    if RuneSubSystem:isCanBeInlay(CurMainPlayer or nil, grid_index) then
      table.insert(t_furnaceStuff, grid_index)
      if not bFind and grid_index == self.curSelectPropsGridIndex then
        bFind = true
      end
      if not self.selectRuneItemDataList[grid_index] then
        self.selectRuneItemDataList[grid_index] = {curSelectRuneGridIndex = nil, lastSelectRuneGridIndex = nil}
      end
    end
  end
  for i = 1, EQUIP_GRID_MAX do
    local grid_index = EQUIP_START_INDEX + i - 1
    if RuneSubSystem:isCanBeInlay(CurMainPlayer or nil, grid_index) then
      table.insert(t_furnaceStuff, grid_index)
      if not bFind and grid_index == self.curSelectPropsGridIndex then
        bFind = true
      end
      if not self.selectRuneItemDataList[grid_index] then
        self.selectRuneItemDataList[grid_index] = {curSelectRuneGridIndex = nil, lastSelectRuneGridIndex = nil}
      end
    end
  end
  if not bFind then
    self.curSelectPropsGridIndex = -1
    self.lastSelectPropsGridIndex = -1
  end
  self:SortInlayItem(t_furnaceStuff)
  self.propsDataList = t_furnaceStuff
  self:InitPropsList()
  self:UpdateRune()
end

function MiniUIRuneMainView:SortInlayItem(list)
  table.sort(list, function(index1, index2)
    local itemId1 = ClientBackpack:getGridItem(index1)
    local itemId2 = ClientBackpack:getGridItem(index2)
    local itemDef1 = ItemDefCsv:get(itemId1)
    local itemDef2 = ItemDefCsv:get(itemId2)
    if itemDef1.StuffType ~= itemDef2.StuffType then
      return itemDef1.StuffType > itemDef2.StuffType
    end
    local c1 = ClientBackpack:getRuneNum(index1)
    local c2 = ClientBackpack:getRuneNum(index2)
    if c1 ~= c2 then
      return c1 > c2
    end
    return itemId1 > itemId2
  end)
end

function MiniUIRuneMainView:InitPropsList()
  local len = #self.propsDataList
  if len == 0 then
    self.curSelectPropsGridIndex = -1
    self.lastSelectPropsGridIndex = -1
  end
  if len < 16 then
    len = 16
  elseif len % 4 ~= 0 then
    len = len + 4 - len % 4
  end
  self.propsItemDatalist = {}
  self.propsList:setNumItems(len)
end

function MiniUIRuneMainView:InitRune()
  local len = #self.runeDataList
  if len < 16 then
    len = 16
  elseif len % 4 ~= 0 then
    len = len + 4 - len % 4
  end
  self.runeItemDataList = {}
  self.runeList:setNumItems(len)
end

function MiniUIRuneMainView:RenderPropsListItem(comp, idx, obj)
  local grid = self.propsDataList[idx + 1]
  local box = tolua.cast(obj, "miniui.GButton")
  local item = box:getChild("item")
  local loader_icon = item:getChild("loader_icon")
  local icon = tolua.cast(item:getChild("icon"), "miniui.GLoader")
  local text = item:getChild("text")
  local text_count = item:getChild("text_count")
  local showBanController = item:getController("isBan")
  local showSelectController = item:getController("isSelect")
  local showActivateController = item:getController("isActivate")
  showBanController:setSelectedIndex(0)
  showSelectController:setSelectedIndex(0)
  showActivateController:setSelectedIndex(0)
  obj:setTouchable(false)
  obj:setCustomData(grid)
  icon:setVisible(false)
  text:setText("")
  text_count:setText("")
  loader_icon:setIcon("ui/mobile/effect/juese_gezi05.png")
  local itemid = -1
  if idx + 1 <= #self.propsDataList then
    self.propsItemDatalist[grid] = item
    obj:setTouchable(true)
    if self.curSelectPropsGridIndex == -1 then
      self:ShowPropsListItemInfo(obj, grid)
      showSelectController:setSelectedIndex(1)
    elseif self.curSelectPropsGridIndex == grid then
      showSelectController:setSelectedIndex(1)
      self:ShowPropsListItemInfo(obj, grid)
    end
    if self.EventPropCount == nil then
      self.EventPropCount = {}
    end
    if #self.EventPropCount < idx + 1 then
      table.insert(self.EventPropCount, idx + 1)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOver, function(obj, context)
        if obj then
          local o = context:getSender()
          if o then
            local grid = obj:getCustomData() or 0
            local itemid = ClientBackpack:getGridItem(grid)
            if itemid and 0 < itemid then
              self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
                local param = {
                  id = itemid,
                  index = grid,
                  isOutSideCall = false,
                  mousePx = 0,
                  mousePy = 0
                }
                if not GetClientInfo():isPC() then
                  param.isOutSideCall = true
                end
                SetNewTips(param)
              end, 0.5, 0)
            end
          end
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOut, function(obj, context)
        if self.schId then
          GetInst("MiniUIScheduler"):unreg(self.schId)
          self.schId = nil
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
      end)
    end
    itemid = ClientBackpack:getGridItem(grid)
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef then
      local tex = MiniuiGetModelIconParams(itemid)
      if tex then
        icon:setTexture(tex)
      else
        tex = MiniuiGetItemIconTexture(itemid)
        if tex then
          icon:setTexture(tex)
        else
          icon:setTexture(GetItemIconMgr():getItemIcon(itemid))
        end
      end
      local userdata_str = ""
      if 0 < grid then
        userdata_str = ClientBackpack:getGridUserdataStr(grid) or ""
      end
      if IsDyeableBlockLua(itemid) and userdata_str ~= "" then
        local defaultid = GetDefaultBlockId(itemid)
        MiniuiSetItemIcon(defaultid, icon, userdata_str)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = GetColorFromBlockInfo(itemid, userdata_str)
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
          icon:setColor({
            r = tempr,
            g = tempg,
            b = tempb
          })
        end
      else
        MiniuiSetItemIcon(itemid, icon, userdata_str)
        icon:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
      icon:setVisible(true)
    end
    local count = ClientBackpack:getGridNum(grid)
    if 1 < count then
      text_count:setText(count)
    end
    local runeCount = ClientBackpack:getRuneNum(grid)
    if 0 < runeCount then
      showActivateController:setSelectedIndex(1)
    else
      showActivateController:setSelectedIndex(0)
    end
  end
end

function MiniUIRuneMainView:RenderRuneListItem(comp, idx, obj)
  local grid = self.runeDataList[idx + 1]
  local box = tolua.cast(obj, "miniui.GButton")
  local item = box:getChild("item")
  local icon = tolua.cast(item:getChild("icon"), "miniui.GLoader")
  local text = item:getChild("text")
  local text_count = item:getChild("text_count")
  local showBanController = item:getController("isBan")
  local showSelectController = item:getController("isSelect")
  showBanController:setSelectedIndex(0)
  showSelectController:setSelectedIndex(0)
  obj:setTouchable(false)
  obj:setCustomData(grid)
  icon:setDraggable(false)
  icon:setVisible(false)
  text:setText("")
  text_count:setText("")
  if idx + 1 <= #self.runeDataList then
    self.runeItemDataList[grid] = item
    obj:setTouchable(true)
    local selectItem = self.selectRuneItemDataList[self.curSelectPropsGridIndex]
    if selectItem and selectItem.curSelectRuneGridIndex == grid then
      showSelectController:setSelectedIndex(1)
    end
    if self.EventCount == nil then
      self.EventCount = {}
    end
    if #self.EventCount < idx + 1 then
      table.insert(self.EventCount, idx + 1)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOver, function(obj, context)
        if obj then
          local o = context:getSender()
          if o then
            local grid = obj:getCustomData()
            self.gridTmp = grid
            self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
              if self.gridTmp ~= nil then
                local itemid = ClientBackpack:getGridItem(self.gridTmp)
                if itemid and 0 < itemid then
                  local param = {
                    id = itemid,
                    index = grid,
                    isOutSideCall = false,
                    mousePx = 0,
                    mousePy = 0
                  }
                  if not GetClientInfo():isPC() then
                    param.isOutSideCall = true
                  end
                  SetNewTips(param)
                end
              end
            end, 0.5, 0)
          end
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOut, function(obj, context)
        if self.schId then
          GetInst("MiniUIScheduler"):unreg(self.schId)
          self.schId = nil
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
      end)
    end
    local itemid = ClientBackpack:getGridItem(grid)
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef then
      local tex = MiniuiGetModelIconParams(itemid)
      if tex then
        icon:setTexture(tex)
      else
        tex = MiniuiGetItemIconTexture(itemid)
        if tex then
          icon:setTexture(tex)
        else
          icon:setTexture(GetItemIconMgr():getItemIcon(itemid))
        end
      end
      local userdata_str = ""
      if 0 < grid then
        userdata_str = ClientBackpack:getGridUserdataStr(grid) or ""
      end
      if IsDyeableBlockLua(itemid) and userdata_str ~= "" then
        local defaultid = GetDefaultBlockId(itemid)
        MiniuiSetItemIcon(defaultid, icon, userdata_str)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = GetColorFromBlockInfo(itemid, userdata_str)
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
          icon:setColor({
            r = tempr,
            g = tempg,
            b = tempb
          })
        end
      else
        MiniuiSetItemIcon(itemid, icon, userdata_str)
        icon:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
      icon:setVisible(true)
    end
    local count = ClientBackpack:getGridNum(grid)
    if 1 < count then
      text_count:setText(count)
    end
  end
end

function MiniUIRuneMainView:UpdateRune()
  if not RuneSubSystem then
    return
  end
  local t_materialRune = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStone(itemId) or isRuneAuthenticate(itemId) then
      if self.curSelectPropsGridIndex ~= -1 then
        if RuneSubSystem:CheckRuneSuitPropToolDef(CurMainPlayer or nil, self.curSelectPropsGridIndex, grid_index) then
          table.insert(t_materialRune, grid_index)
        end
      else
        table.insert(t_materialRune, grid_index)
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStone(itemId) or isRuneAuthenticate(itemId) then
      if self.curSelectPropsGridIndex ~= -1 then
        if RuneSubSystem:CheckRuneSuitPropToolDef(CurMainPlayer or nil, self.curSelectPropsGridIndex, grid_index) then
          table.insert(t_materialRune, grid_index)
        end
      else
        table.insert(t_materialRune, grid_index)
      end
    end
  end
  self:SortRune(t_materialRune)
  self.runeDataList = t_materialRune
  self:InitRune()
  local selectItem = self.selectRuneItemDataList[self.curSelectPropsGridIndex]
  if selectItem then
    self:OnShowRuneBox(selectItem.curSelectRuneGridIndex)
  else
    self:OnShowRuneBox(nil)
  end
end

function MiniUIRuneMainView:SortRune(list)
  table.sort(list, function(index1, index2)
    local itemId1 = ClientBackpack:getGridItem(index1)
    local itemId2 = ClientBackpack:getGridItem(index2)
    local c1 = getRuneStoneCategory(itemId1)
    local c2 = getRuneStoneCategory(itemId2)
    if c1 ~= c2 then
      return c1 < c2
    end
    local l1 = getRuneStoneLevel(itemId1)
    local l2 = getRuneStoneLevel(itemId2)
    return l1 > l2
  end)
end

function MiniUIRuneMainView:OnClickPropsItem(content)
  local obj = tolua.cast(content:getData(), "miniui.GComponent")
  local item = obj:getChild("item")
  local grid = obj:getCustomData()
  local showSelectController = item:getController("isSelect")
  showSelectController:setSelectedIndex(1)
  if ClientBackpack:getGridItem(grid) > 0 and not GetClientInfo():isPC() then
    local itemid = ClientBackpack:getGridItem(grid)
    if itemid and 0 < itemid then
      local param = {
        id = itemid,
        index = grid,
        isOutSideCall = true,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    end
  elseif not GetClientInfo():isPC() then
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
  end
  self:ShowPropsListItemInfo(obj, grid)
end

function MiniUIRuneMainView:ShowPropsListItemInfo(propsItem, grid_index)
  if self.curSelectPropsGridIndex ~= grid_index then
    self.lastSelectPropsGridIndex = self.curSelectPropsGridIndex
    self.curSelectPropsGridIndex = grid_index
    local lastSelectPropsItem = self.propsItemDatalist[self.lastSelectPropsGridIndex]
    if lastSelectPropsItem then
      local showSelectController = lastSelectPropsItem:getController("isSelect")
      showSelectController:setSelectedIndex(0)
    end
    self:UpdatePropsItemInfo(grid_index)
    self:UpdateRune()
    self:OnShowMaterialBox(self.curSelectMaterialList)
  end
end

function MiniUIRuneMainView:ShowRuneDataListItemInfo(propsItem, grid_index)
  if self.selectRuneItemDataList[self.curSelectPropsGridIndex].curSelectRuneGridIndex ~= grid_index then
    self.selectRuneItemDataList[self.curSelectPropsGridIndex].lastSelectRuneGridIndex = self.selectRuneItemDataList[self.curSelectPropsGridIndex].curSelectRuneGridIndex
    self.selectRuneItemDataList[self.curSelectPropsGridIndex].curSelectRuneGridIndex = grid_index
    local lastSelectRuneItem = self.runeItemDataList[self.selectRuneItemDataList[self.curSelectPropsGridIndex].lastSelectRuneGridIndex]
    if lastSelectRuneItem then
      local showSelectController = lastSelectRuneItem:getController("isSelect")
      showSelectController:setSelectedIndex(0)
    end
  end
end

function MiniUIRuneMainView:DetachView(actorView)
  if not actorView then
    return
  end
  if self.actor then
    for _, v in pairs(self.modelEffects) do
      UIActorBodyManager:stopMotion(self.actor, v)
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(self.actor)
    else
      self.actor:detachUIModelView(actorView)
    end
  end
  actorView:detachRootNode()
end

function MiniUIRuneMainView:OnShowModelView(itemParam)
  if itemParam.itemid == nil or itemParam.itemDef == nil then
    self.model3dview:setVisible(false)
    return
  end
  local weaponScale = self.weaponScaleDef[itemParam.itemid]
  if weaponScale == nil then
    weaponScale = {}
  end
  if weaponScale[1] == nil or weaponScale[1] == 0 then
    weaponScale[1] = 1
  end
  if weaponScale[2] == nil or weaponScale[2] == 0 then
    weaponScale[2] = 150
  end
  if weaponScale[3] == nil or weaponScale[3] == 0 then
    weaponScale[3] = self.weaponView.cameraLookAt[2]
  end
  if weaponScale[4] == nil or weaponScale[4] == 0 then
    weaponScale[4] = self.weaponView.actorRotateAngle
  end
  if not self.actorRotateAngleDataList[self.curSelectPropsGridIndex] then
    self.actorRotateAngleDataList[self.curSelectPropsGridIndex] = weaponScale[4]
  end
  self.model3dview:setVisible(true)
  local view = self.model3dview:getOrInitModelView()
  if view then
    self:DetachView(view)
  else
    return
  end
  
  local function isDoubleWeapon(itemid)
    if 540000 <= itemid and itemid <= 545000 then
      return true
    end
    return false
  end
  
  if isDoubleWeapon(itemParam.itemid) then
    MiniuiSetItemIcon(itemParam.itemid, self.icon2dview)
    self.model3dview:setVisible(false)
    self.icon2dview:setVisible(true)
  else
    self.actor = UIActorBodyManager:getItemsBody(itemParam.itemid)
    self:UpdateEffects(itemParam)
    if self.actor then
      for _, v in pairs(self.modelEffects) do
        UIActorBodyManager:playMotion(self.actor, v)
      end
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:attachActorBody(self.actor, 0, false)
      else
        self.actor:attachUIModelView(view, 0, false)
      end
    end
    self.model3dview:setVisible(true)
    self.icon2dview:setVisible(false)
  end
  local weaponViewDef = self.weaponView
  view:setCameraWidthFov(weaponViewDef.cameraWidthFov)
  view:setCameraLookAt(weaponViewDef.cameraLookAt[1], weaponScale[3], weaponViewDef.cameraLookAt[3], weaponViewDef.cameraLookAt[4], weaponViewDef.cameraLookAt[5], weaponViewDef.cameraLookAt[6])
  local posX = weaponViewDef.actorPosition[1] or 0
  view:setRotateAngle(self.actorRotateAngleDataList[self.curSelectPropsGridIndex])
  if self.actor then
    self.actor:setScale(weaponScale[1])
  end
end

function MiniUIRuneMainView:ReinitRuneEffectList()
  for i = 1, self.InlayGridNum do
    index = RUNE_INLAY_CONTAINER_INDEX + i - 1
    local inlayGrid = self.contentNode:getChild("n8" .. i)
    local enableEffect = inlayGrid:getChild("n7")
    local runeEffectText = inlayGrid:getChild("n3")
    local runeSelectController = inlayGrid:getController("isSelect")
    runeSelectController:setSelectedIndex(0)
    local runeTextColorController = inlayGrid:getController("color")
    runeTextColorController:setSelectedIndex(2)
    enableEffect:setVisible(false)
    runeEffectText:setText(GetS("2153"))
    local table = {}
    table.grid = inlayGrid
    inlayGrid:setCustomData(i - 1)
    inlayGrid:setTouchable(false)
    table.enableEffect = enableEffect
    table.runeEffectText = runeEffectText
    table.runeSelectController = runeSelectController
    table.runeTextColorController = runeTextColorController
    GetInst("MiniUIEventDispatcher"):addEventListener(inlayGrid, UIEventType_Click, function(obj, context)
      if obj then
        local o = context:getSender()
        if o then
          if self.curSelectInlayGridIndex ~= nil then
            self.lastSelectInlayGridIndex = self.curSelectInlayGridIndex
            self.lastSelectInlayItem = self.curSelectInlayItem
          end
          if self.curSelectInlayGridIndex == obj:getCustomData() then
            return
          end
          self.curSelectInlayItem = obj
          self.curSelectInlayGridIndex = obj:getCustomData()
          obj:getController("isSelect"):setSelectedIndex(1)
          if self.lastSelectInlayItem then
            self.lastSelectInlayItem:getController("isSelect"):setSelectedIndex(0)
          end
        end
      end
    end)
    self.InlayGridList[index] = table
  end
end

function MiniUIRuneMainView:UpdatePropsItemInfo(grid_index)
  if grid_index == -1 then
    self.model3dview:setVisible(false)
    self.equipName:setVisible(false)
    self.equipName:setText("")
    self.icon2dview:setVisible(false)
    self.runeEffectTipLogo:setVisible(false)
    self.runeEffectTip:setVisible(false)
    self.runeEffectTip:setText("")
    return
  end
  local itemid = ClientBackpack:getGridItem(grid_index)
  local itemDef = MiniuiGetItemDef(itemid)
  if not itemDef then
    return
  end
  local itemParam = {}
  itemParam.grid_index = grid_index
  itemParam.itemid = itemid
  itemParam.itemDef = itemDef
  threadpool:work(function()
    self:OnShowModelView(itemParam)
  end)
  self.equipName:setText(itemDef.Name)
  self.equipName:setVisible(true)
  self.runeEffectTipLogo:setVisible(true)
  self.runeEffectTip:setVisible(true)
  local runeEffectText = "[color=#0aaa1a]" .. itemDef.Name .. "[/color]" .. GetS(2142)
  self.runeEffectTip:setText(runeEffectText)
  self:UpdateInlayGridList(itemParam)
end

local function getEff(grid_index, effecttype)
  local ret = {}
  local numenchant = ClientBackpack:getGridEnchantNum(grid_index)
  if 0 < numenchant then
    for i = 1, numenchant do
      local def = DefMgr:getEnchantDef(ClientBackpack:getGridEnchantId(grid_index, i - 1))
      if def then
        local effect = effecttype == 1 and def.effect2 or def.effect
        if effect then
          table.insert(ret, effect)
        end
      end
    end
  else
    local num = ClientBackpack:getRuneNum(grid_index)
    local runeEffectName
    local highLevel = 0
    for i = 1, num do
      local runeItem = ClientBackpack:getRuneItem(grid_index, i - 1)
      if runeItem then
        local def = runeItem:getRuneDef()
        local runeLevel = runeItem.rune_id % 100
        if highLevel < runeLevel then
          highLevel = runeLevel
          runeEffectName = getHandRuneEffectName(runeItem.rune_id)
        end
        if def then
          local effect = effecttype == 1 and def.effect2 or def.effect
          if effect then
            table.insert(ret, effect)
          end
        end
      end
    end
    if runeEffectName then
      table.insert(ret, runeEffectName)
    end
  end
  return ret
end

function MiniUIRuneMainView:UpdateEffects(itemParam)
  local itemid = itemParam.itemid
  local toolDef = ToolDefCsv:get(itemid)
  if not toolDef then
    return {}
  end
  local effecttype = math.modf(toolDef.EnchantEffectScale / 10000)
  self.modelEffects = getEff(itemParam.grid_index, effecttype) or {}
end

function MiniUIRuneMainView:UpdateInlayGridList(itemParam)
  local itemid = itemParam.itemid
  local itemDef = itemParam.itemDef
  if not itemDef then
    return
  end
  local stuffNum = getNumOfItemCanAddRune(itemDef.StuffType) or 0
  for k, v in pairs(self.InlayGridList) do
    v.grid:getChild("n7"):setVisible(false)
    v.grid:getChild("n0"):setVisible(true)
    v.grid:getChild("n1"):setVisible(true)
    v.grid:getChild("n2"):setVisible(true)
    v.grid:getChild("n3"):setVisible(true)
    v.grid:getChild("n4"):setVisible(true)
    if stuffNum > k - RUNE_INLAY_CONTAINER_INDEX then
      v.grid:setVisible(true)
      v.grid:setTouchable(false)
      v.runeEffectText:setVisible(true)
      v.runeEffectText:setText(GetS("2153"))
      v.runeTextColorController:setSelectedIndex(2)
      v.enableEffect:setVisible(false)
      v.runeSelectController:setSelectedIndex(0)
    else
      v.enableEffect:setVisible(false)
      v.grid:setVisible(false)
      v.grid:setTouchable(false)
    end
  end
  local runeNum = ClientBackpack:getRuneNum(itemParam.grid_index) or 0
  local maxNum = math.min(stuffNum, runeNum + 1)
  local find = false
  local tempSelectController
  for i = 1, maxNum do
    local index = RUNE_INLAY_CONTAINER_INDEX + i - 1
    local lt = self.InlayGridList[index]
    lt.grid:setVisible(true)
    lt.runeEffectText:setVisible(true)
    local id = 0
    local gridRuneItemData
    if i <= runeNum then
      gridRuneItemData = ClientBackpack:getRuneItem(itemParam.grid_index, i - 1)
      if gridRuneItemData then
        id = gridRuneItemData:getRuneItemId()
      end
    end
    local runeDesc = GetRuneDisplayName(itemParam.grid_index)
    if 0 < id then
      local runeDescLen = Utf8StringLen(runeDesc[i])
      local runeTextItem = lt.runeEffectText
      local orgSize = runeTextItem:getWidth()
      runeTextItem:setText(runeDesc[i])
      local runeTextSize = runeTextItem:getTextSize()
      local runeDescString = runeDesc[i]
      if orgSize < runeTextSize.width then
        local finalLen = orgSize * runeDescLen / runeTextSize.width
        finalLen = math.floor(finalLen) - 3
        runeDescString = Utf8StringSub(runeDesc[i], finalLen)
        runeDescString = runeDescString .. "..."
      end
      runeTextItem:setText(runeDescString)
      runeTextItem:setVisible(true)
      lt.runeTextColorController:setSelectedIndex(0)
      if self.curSelectInlayGridIndex == i - 1 then
        tempSelectController = lt.runeSelectController
      end
    elseif not find then
      self.curSelectInlayGridIndex = i - 1
      self.curSelectInlayItem = lt.grid
      find = true
      lt.runeEffectText:setText(GetS("2152"))
      lt.runeTextColorController:setSelectedIndex(1)
      self.runeEffectTipLogo:setVisible(true)
      local runeEffectText = "[color=#0aaa1a]" .. itemDef.Name .. "[/color]" .. GetS(2142)
      self.runeEffectTip:setText(runeEffectText)
    else
      lt.grid:setTouchable(false)
      lt.runeEffectText:setText(GetS("2153"))
      lt.runeTextColorController:setSelectedIndex(2)
    end
  end
  if not find then
    for i = 1, maxNum do
      local index = RUNE_INLAY_CONTAINER_INDEX + i - 1
      local lt = self.InlayGridList[index]
      lt.grid:setTouchable(true)
      if not self.curSelectInlayGridIndex then
        self.curSelectInlayGridIndex = i - 1
        self.curSelectInlayItem = lt.grid
        tempSelectController = lt.runeSelectController
      elseif maxNum <= self.curSelectInlayGridIndex then
        self.curSelectInlayGridIndex = i - 1
        self.curSelectInlayItem = lt.grid
        tempSelectController = lt.runeSelectController
      end
    end
    self.runeEffectTipLogo:setVisible(true)
    self.runeEffectTip:setText(GenerateUBBStr(GetS(2143)))
    if tempSelectController then
      tempSelectController:setSelectedIndex(1)
    end
  elseif tempSelectController then
    tempSelectController:setSelectedIndex(0)
  end
end

function MiniUIRuneMainView:OnClickRuneItem(content)
  if not RuneSubSystem then
    return
  end
  local obj = tolua.cast(content:getData(), "miniui.GComponent")
  local grid = obj:getCustomData()
  local item = obj:getChild("item")
  local showSelectController = item:getController("isSelect")
  showSelectController:setSelectedIndex(1)
  if ClientBackpack:getGridItem(grid) > 0 and not GetClientInfo():isPC() then
    local itemid = ClientBackpack:getGridItem(grid)
    if itemid and 0 < itemid then
      local param = {
        id = itemid,
        index = grid,
        isOutSideCall = true,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    end
  elseif not GetClientInfo():isPC() then
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
  end
  threadpool:work(function()
    self:ShowRuneDataListItemInfo(obj, grid)
    self:OnShowRuneBox(grid)
  end)
end

function MiniUIRuneMainView:OnShowRuneBox(grid)
  if grid == nil then
    self.masterRuneIcon:setVisible(false)
    self.masterRuneNumText:setText("")
    self.masterRuneText:setText(GetS("2148"))
    local selectItem = self.selectRuneItemDataList[self.curSelectPropsGridIndex]
    if selectItem then
      local curSelectRuneItem = self.runeItemDataList[selectItem.curSelectRuneGridIndex]
      if curSelectRuneItem then
        local showSelectController = curSelectRuneItem:getController("isSelect")
        showSelectController:setSelectedIndex(0)
        selectItem.curSelectRuneGridIndex = nil
      end
    end
    return
  end
  local itemid = ClientBackpack:getGridItem(grid)
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef then
    local tex = MiniuiGetModelIconParams(itemid)
    if tex then
      self.masterRuneIcon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemid)
      if tex then
        self.masterRuneIcon:setTexture(tex)
      else
        self.masterRuneIcon:setTexture(GetItemIconMgr():getItemIcon(itemid))
      end
    end
    local userdata_str = ""
    if self.curSelectPropsGridIndex > 0 then
      userdata_str = ClientBackpack:getGridUserdataStr(self.curSelectPropsGridIndex) or ""
    end
    if IsDyeableBlockLua(itemid) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(itemid)
      MiniuiSetItemIcon(defaultid, self.masterRuneIcon, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(itemid, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
        self.masterRuneIcon:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      end
    else
      MiniuiSetItemIcon(itemid, self.masterRuneIcon, userdata_str)
      self.masterRuneIcon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
    self.masterRuneIcon:setVisible(true)
  end
  local count = ClientBackpack:getGridNum(grid)
  if 0 < count then
    self.masterRuneNumText:setText(count)
    self.masterRuneText:setText(itemDef.Name)
  else
    self.masterRuneNumText:setText("")
    self.masterRuneText:setText(GetS("2148"))
    self.masterRuneIcon:setVisible(false)
  end
end

function MiniUIRuneMainView:OnShowMaterialBox(selectItemList)
  self.curSelectMaterialList = selectItemList
  self.curSelectMaterialGridIndex = nil
  local propItem = self.curSelectMaterialList[self.curSelectPropsGridIndex]
  if propItem then
    self.curSelectMaterialGridIndex = propItem.curSelectGridIndex
  end
  if self.curSelectMaterialGridIndex == nil then
    self.subMaterialIcon:setVisible(false)
    self.subMaterialNumTxt:setText("")
    self.subMaterialText:setText(GetS("2149"))
    self.addIcon:setVisible(true)
    return
  end
  local itemid = ClientBackpack:getGridItem(self.curSelectMaterialGridIndex)
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef then
    local tex = MiniuiGetModelIconParams(itemid)
    if tex then
      self.subMaterialIcon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemid)
      if tex then
        self.subMaterialIcon:setTexture(tex)
      else
        self.subMaterialIcon:setTexture(GetItemIconMgr():getItemIcon(itemid))
      end
    end
    local userdata_str = ""
    if self.curSelectMaterialGridIndex > 0 then
      userdata_str = ClientBackpack:getGridUserdataStr(self.curSelectMaterialGridIndex) or ""
    end
    if IsDyeableBlockLua(itemid) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(itemid)
      MiniuiSetItemIcon(defaultid, self.subMaterialIcon, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(itemId, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
        self.subMaterialIcon:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      end
    else
      MiniuiSetItemIcon(itemid, self.subMaterialIcon, userdata_str)
      self.subMaterialIcon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
    self.subMaterialIcon:setVisible(true)
  end
  local count = ClientBackpack:getGridNum(self.curSelectMaterialGridIndex)
  if 0 < count then
    self.subMaterialNumTxt:setText(count)
    self.subMaterialText:setText(itemDef.Name)
    self.addIcon:setVisible(false)
  else
    self.subMaterialNumTxt:setText("")
    self.subMaterialText:setText(GetS("2149"))
    self.subMaterialIcon:setVisible(false)
    self.addIcon:setVisible(true)
  end
end

function MiniUIRuneMainView:EnableTouchInlayItem(enable)
  for i = 1, self.InlayGridNum do
    local index = RUNE_INLAY_CONTAINER_INDEX + i - 1
    local lt = self.InlayGridList[index]
    lt.grid:setTouchable(enable)
  end
  self.activationBtn:setTouchable(enable)
end

function MiniUIRuneMainView:ActivationRune()
  if self.curSelectPropsGridIndex == -1 then
    ShowGameTips(GetS(2144), 3)
    return
  elseif not self.selectRuneItemDataList[self.curSelectPropsGridIndex] or not self.selectRuneItemDataList[self.curSelectPropsGridIndex].curSelectRuneGridIndex then
    ShowGameTips(GetS(2145), 3)
    return
  elseif self.curSelectInlayGridIndex == nil then
    self.runeEffectTipLogo:setVisible(true)
    self.runeEffectTip:setText(GenerateUBBStr(GetS(2143)))
    return
  end
  local curSelectRuneGridIndex = self.selectRuneItemDataList[self.curSelectPropsGridIndex].curSelectRuneGridIndex
  local runeItemId = -1
  if curSelectRuneGridIndex then
    runeItemId = ClientBackpack:getGridItem(curSelectRuneGridIndex)
  end
  if not isRuneStone(runeItemId) and not isRuneAuthenticate(runeItemId) then
    ShowGameTips(GetS(2145), 3)
    return
  end
  self:EnableTouchInlayItem(false)
  if self.curSelectInlayGridIndex then
    local type = RuneSubSystem:CheckRuneCanBeInlay(CurMainPlayer or nil, curSelectRuneGridIndex, self.curSelectPropsGridIndex, self.curSelectInlayGridIndex)
    if type == 0 then
      local toitem = 0
      local gridRuneItemData = ClientBackpack:getRuneItem(self.curSelectPropsGridIndex, self.curSelectInlayGridIndex)
      if gridRuneItemData then
        toitem = gridRuneItemData:getRuneItemId()
      end
      local result = -1
      if self.curSelectMaterialGridIndex then
        local materialid = ClientBackpack:getGridItem(self.curSelectMaterialGridIndex)
        local materialDef = MiniuiGetItemDef(materialid)
        if materialDef then
          self.lastMaterialName = materialDef.Name
        else
          self.lastMaterialName = nil
        end
      end
      setStaticData(self.curSelectPropsGridIndex, curSelectRuneGridIndex, self.curSelectMaterialGridIndex or -1)
      if 0 < toitem then
        result = RuneSubSystem:GenerateReplaceInlayLua(CurMainPlayer or nil, self.curSelectPropsGridIndex, curSelectRuneGridIndex, self.curSelectMaterialGridIndex or -1, self.curSelectInlayGridIndex)
      else
        result = RuneSubSystem:GenerateAddInlayLua(CurMainPlayer or nil, self.curSelectPropsGridIndex, curSelectRuneGridIndex, self.curSelectMaterialGridIndex or -1)
      end
      if result ~= -1 then
        print("GenerateAndInlayLua success!", ret)
      end
    elseif type == -7 then
      ShowGameTips(GetS(2090), 3)
      self:EnableTouchInlayItem(true)
    elseif type == -8 then
      self.runeEffectTipLogo:setVisible(true)
      self.runeEffectTip:setText(GenerateUBBStr(GetS(2143)))
      self:EnableTouchInlayItem(true)
    end
  end
end

function MiniUIRuneMainView:UnRegistEvent()
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.rootNode, "GE_RUNE_RESULT")
  if self.runeResultCallback then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, GameEventType.RuneResult, self.runeResultCallback)
  end
  GetInst("MiniUIComponents"):clearCallback(self.propsList, "GList.itemRenderer", nil)
  GetInst("MiniUIComponents"):clearCallback(self.runeList, "GList.itemRenderer", nil)
end

function MiniUIRuneMainView:RegistEvent()
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_RUNE_RESULT", function(obj, eventName)
    self:RuneResult_Event()
    onRuneResult(obj, context)
  end)
  self.runeResultCallback = SubscribeGameEvent(nil, GameEventType.RuneResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RuneResult, context)
    arg1 = GameEventType.RuneResult
    self:RuneResult_Event()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.propsList, UIEventType_ClickItem, function(obj, context)
    self:OnClickPropsItem(context)
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  GetInst("MiniUIComponents"):setCallback(self.propsList, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderPropsListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.runeList, UIEventType_ClickItem, function(obj, context)
    self:OnClickRuneItem(context)
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  GetInst("MiniUIComponents"):setCallback(self.runeList, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderRuneListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.activationBtn, UIEventType_Click, function(obj, context)
    self:ActivationRune()
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.model3dview, UIEventType_TouchBegin, function(obj, context)
    if self.ModelviewTouchBegin then
      self:ModelviewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.model3dview, UIEventType_TouchMove, function(obj, context)
    if self.ModelviewTouchMove then
      self:ModelviewTouchMove(obj, context)
    end
  end)
end

function MiniUIRuneMainView:EnableActivationEffect(curSelectInlayItem, enable)
  if not curSelectInlayItem then
    return
  end
  curSelectInlayItem:getChild("n7"):setVisible(enable)
  curSelectInlayItem:getChild("n0"):setVisible(not enable)
  curSelectInlayItem:getChild("n1"):setVisible(not enable)
  curSelectInlayItem:getChild("n2"):setVisible(not enable)
  curSelectInlayItem:getChild("n3"):setVisible(not enable)
  curSelectInlayItem:getChild("n4"):setVisible(not enable)
end

function MiniUIRuneMainView:RuneResult_Event()
  local eventData = GameEventQue:getCurEvent()
  local grid_index = eventData.body.runeresult.gridindex
  local result = eventData.body.runeresult.ret
  local type = eventData.body.runeresult.type
  if type == 5 or type == 6 then
    if 0 <= result then
      if 0 < result and self.lastMaterialName then
        if result == 2 then
          ShowGameTipsWithoutFilter(GetS(2146, self.lastMaterialName), 3)
        elseif result == 1 then
          ShowGameTipsWithoutFilter(GetS(2147, self.lastMaterialName), 3)
        end
        self.lastMaterialName = nil
      end
      if self.curSelectInlayItem then
        self:EnableActivationEffect(self.curSelectInlayItem, true)
      end
      GetMusicManager():PlaySound2D("sounds/ui/plant/plant_item_open.ogg", 1)
    else
      local itemid = ClientBackpack:getGridItem(self.selectRuneItemDataList[self.curSelectPropsGridIndex].curSelectRuneGridIndex)
      local itemDef = MiniuiGetItemDef(itemid)
      ShowGameTips(GetS(2147, itemDef.Name), 3)
    end
    threadpool:delay(1, function()
      if tolua.isnull(self.rootNode) then
        return
      end
      self:EnableTouchInlayItem(true)
      self:UpdateInlayEquip()
      self:OnShowMaterialBox(self.curSelectMaterialList)
      self:UpdatePropsItemInfo(self.curSelectPropsGridIndex)
    end)
  end
end

function MiniUIRuneMainView:ModelviewTouchBegin(obj, context)
  local viewUI = self.model3dview:getOrInitModelView()
  self.weaponView.yawAngle = viewUI:getCameraYaw()
  self.weaponView.pitchAngle = viewUI:getCameraPitch()
  local pos = viewUI:getCameraPosition()
  self.weaponView.cameraX, self.weaponView.cameraY, self.weaponView.cameraZ = pos.x, pos.y, pos.z
  self.weaponView.rotateDir = ""
  self.weaponView.start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function MiniUIRuneMainView:ModelviewTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local viewUI = self.model3dview:getOrInitModelView()
  local deltaY = cur_pos.y - self.weaponView.start_pos.y
  local deltaX = cur_pos.x - self.weaponView.start_pos.x
  if self.weaponView.rotateDir == "" then
    if math.abs(deltaY) > math.abs(deltaX) then
      self.weaponView.rotateDir = "vertical"
    elseif math.abs(deltaY) < math.abs(deltaX) then
      self.weaponView.rotateDir = "horizontal"
    end
  end
  if self.weaponView.rotateDir == "horizontal" then
    local angleX = self.weaponView.yawAngle + deltaX
    self.actorRotateAngleDataList[self.curSelectPropsGridIndex] = -angleX
    viewUI:setRotateAngle(-angleX)
    local r = self.weaponView.view_radius
    local tmpR = math.cos(math.rad(self.weaponView.pitchAngle)) * r
    local z = math.cos(math.rad(angleX)) * tmpR
    local x = math.sin(math.rad(angleX)) * tmpR
  end
end
