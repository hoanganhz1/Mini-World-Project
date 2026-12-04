local SettingItemGrid = ClassEx("SettingItemGrid", ClassList.SettingItemBase)
local itemCfg = {
  PlayerEquip = {list = 2, item = 1},
  PlayerShort = {list = 2, item = 1},
  PlayerBackPack = {list = 2, item = 1},
  PlayerBlockOperate = {list = 2, item = 2},
  PlayerBehaviorOperate = {list = 2, item = 2},
  GamePlayerSaveData = {list = 2, item = 2},
  [GMRULE_BGMUSICMODE] = {list = 0, item = 0},
  GameRankIcon = {list = 0, item = 0}
}

function SettingItemGrid:Init(param)
  self.m_CurData = {}
  self.m_gotoview = nil
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemGrid:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.list = self.root:getChild("list")
    self.gap = self.widgets.list:getColumnGap()
    self.renderhandler = GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
      if self.OnItemRenderer then
        self:OnItemRenderer(comp, idx, obj)
      end
    end)
  end
end

function SettingItemGrid:OnRemove()
  if self.renderhandler then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.renderhandler)
    self.renderhandler = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
  if self.lastMusicIndex then
    self:PreviewBackGroundMusic(-1)
  end
  self.m_gotoview = nil
  self.config.oper = false
end

function SettingItemGrid:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    local curController = item:getController("c1")
    if curController then
      if itemCfg[self.config.ruleid] then
        curController:setSelectedIndex(itemCfg[self.config.ruleid].item)
      else
        curController:setSelectedIndex(0)
      end
    end
    idx = idx + 1
    item:setCustomData(idx)
    self.widgets.list:removeSelection(idx - 1)
    local data = self.m_CurData[idx]
    local title = item:getChild("title")
    local selected = item:getChild("selected")
    local selecttag2 = item:getChild("selecttag2")
    if selected then
      selected:setVisible(false)
    end
    if selecttag2 then
      selecttag2:setVisible(false)
    end
    if title then
      if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
        local EquipName = {
          GetS(33016),
          GetS(33017),
          GetS(33018),
          GetS(33019),
          GetS(33020)
        }
        title:setText(EquipName[idx])
      elseif self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerShort or self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerBackPack then
        if data.itemid == 0 then
          title:setText("")
        else
          local itemDef = ItemDefCsv:get(data.itemid)
          if itemDef then
            title:setText(itemDef.Name)
          end
        end
      else
        title:setText(self.config.optionNames[idx] or "")
        if self.config.ruleid == GMRULE_BGMUSICMODE or self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankIcon then
          local curdata
          if self.config.ruleid == GMRULE_BGMUSICMODE then
            curdata = self.config:getValue()
          elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankIcon then
            curdata = self.config:getValue(self.param.ix)
          end
          if data == curdata.value then
            if selected then
              selected:setVisible(true)
            end
            self.widgets.list:addSelection(idx - 1, false)
          end
        elseif data.value then
          local type = 0
          if itemCfg[self.config.ruleid] then
            type = itemCfg[self.config.ruleid].item
          end
          if type == 0 then
            if selected then
              selected:setVisible(true)
            end
          elseif (type == 1 or type == 2) and selecttag2 then
            selecttag2:setVisible(true)
          end
          self.widgets.list:addSelection(idx - 1, false)
        end
      end
    end
    local icon = item:getChild("icon")
    if icon then
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
      if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
        local icount = item:getChild("num")
        icount:setText("")
        if data.itemid == 0 then
          icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_equip_" .. idx)
        else
          GetInst("UGCCommon"):RefItemIcon(icon, 2, data.itemid)
        end
      elseif self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerShort or self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerBackPack then
        local icount = item:getChild("num")
        if data.itemid == 0 then
          icon:setIcon("ui://ugc_resourcesidebar/Image/icon_add")
          icount:setText("")
        else
          icount:setText(tostring(data.itemnum))
          GetInst("UGCCommon"):RefItemIcon(icon, 2, data.itemid)
        end
      elseif self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerBlockOperate or self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerBehaviorOperate then
        icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_permit_" .. data.option)
      elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GamePlayerSaveData then
        icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_savedata_" .. data.option)
      elseif self.config.ruleid == GMRULE_BGMUSICMODE then
        local selecttag = item:getChild("selecttag")
        selecttag:setVisible(true)
        if data == 48 then
          icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_music_1")
          selecttag:setVisible(false)
        elseif data == 9 then
          selecttag:setVisible(false)
          icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_music_3")
        else
          icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_music_2")
        end
      elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankIcon then
        local selecttag = item:getChild("selecttag")
        selecttag:setVisible(false)
        if idx == 1 then
          icon:setIcon("ui://ugc_resourcesidebar/Image/icons/icon_rank_" .. idx - 1)
        else
          icon:setIcon("ui://ugc_common/icon/icon_rank_" .. idx - 1)
          icon:setColor({
            r = 0,
            g = 0,
            b = 0
          })
        end
      end
    end
    local curController2 = item:getController("c2")
    if curController2 then
      if self.config.oper == true then
        curController2:setSelectedIndex(1)
      elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankIcon then
        curController2:setSelectedIndex(2)
      else
        curController2:setSelectedIndex(0)
      end
    end
    local deleteBtn = item:getChild("deleteBtn")
    if deleteBtn then
      if item.deleteBtnKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(deleteBtn, item.deleteBtnKey)
        item.deleteBtnKey = nil
      end
      item.deleteBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(deleteBtn, UIEventType_Click, function(obj, context)
        if self.config.removeValue then
          local teamid = -1
          if type(self.param) == "table" then
            teamid = self.param.teamid or -1
          else
            teamid = self.param
          end
          self.config:removeValue(idx, teamid)
          if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
            self.m_CurData = self.config:getValue(self.param.teamid)
            local has = false
            for i = 1, #self.m_CurData do
              local data = self.m_CurData[i]
              if data.itemid ~= 0 then
                has = true
              end
            end
            if not has then
              self.config.oper = false
            end
          end
          self:Refresh()
        end
      end)
    end
    if item.touchbeginKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.touchbeginKey)
      item.touchbeginKey = nil
    end
    item.touchbeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_TouchBegin, function(obj, context)
      self.isTouchBegin = true
      self.start_pos = context:getInput():getPosition()
      self.cur_pos = self.start_pos
      self.chaY = 0
      context:captureTouch()
    end)
    if item.touchmoveKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.touchmoveKey)
      item.touchmoveKey = nil
    end
    item.touchmoveKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_TouchMove, function(obj, context)
      local oldpos = self.cur_pos
      self.cur_pos = context:getInput():getPosition()
      local chaY = math.abs(self.cur_pos.y - oldpos.y)
      self.chaY = self.chaY + chaY
      if self.chaY > 5 then
        self.isTouchBegin = false
      end
    end)
    if item.touchendKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.touchendKey)
      item.touchendKey = nil
    end
    item.touchendKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_TouchEnd, function(obj, context)
      if self.isTouchBegin then
        self:OnItemClick(item)
        self.isTouchBegin = false
      end
    end)
    if item.exitKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.exitKey)
      item.exitKey = nil
    end
    item.exitKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Exit, function(obj, context)
      if deleteBtn and item.deleteBtnKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(deleteBtn, item.deleteBtnKey)
        item.deleteBtnKey = nil
      end
      if item.touchbeginKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.touchbeginKey)
        item.touchbeginKey = nil
      end
      if item.touchmoveKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.touchmoveKey)
        item.touchmoveKey = nil
      end
      if item.touchendKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.touchendKey)
        item.touchendKey = nil
      end
      if item.exitKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.exitKey)
        item.exitKey = nil
      end
    end)
  end
end

function SettingItemGrid:OnItemClick(item)
  if self.config.oper == true then
    return
  end
  if item then
    local teamid = -1
    if type(self.param) == "table" then
      teamid = self.param.teamid or -1
    else
      teamid = self.param
    end
    local ix = item:getCustomData()
    if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
      GetInst("UIManager"):Open("BasicSettingEquipSetting", {equipType = ix})
      self.m_gotoview = "BasicSettingEquipSetting"
    elseif self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerBackPack then
      GetInst("UIManager"):Open("BasicSettingItemSetting", {itemType = 0, teamID = teamid})
      self.m_gotoview = "BasicSettingItemSetting"
    elseif self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerShort then
      self.m_gotoview = "BasicSettingItemSetting"
      GetInst("UIManager"):Open("BasicSettingItemSetting", {itemType = 1, teamID = teamid})
    elseif self.m_CurData[ix] then
      if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankIcon then
        self.config:setValue({ix = ix}, self.param)
      elseif self.config.ruleid ~= GMRULE_BGMUSICMODE then
        self.m_CurData[ix].value = not self.m_CurData[ix].value
        self.config:setValue(self.m_CurData[ix], teamid)
      else
        self.config:setValue({
          value = self.m_CurData[ix]
        })
        local children = self.widgets.list:getChildren()
        for i = 1, #children do
          local item = children[i]
          local selecttag = item:getChild("selecttag")
          if ix == i then
            if self.lastMusicIndex == ix then
              self:PreviewBackGroundMusic(-1)
              if selecttag then
                selecttag:setIcon("ui://ugc_resourcesidebar/Image/icon_music_play")
              end
              self.lastMusicIndex = nil
            else
              self:PreviewBackGroundMusic(self.m_CurData[ix])
              if selecttag then
                selecttag:setIcon("ui://ugc_resourcesidebar/Image/icon_music_stop")
              end
              self.lastMusicIndex = ix
            end
          elseif selecttag then
            selecttag:setIcon("ui://ugc_resourcesidebar/Image/icon_music_play")
          end
        end
      end
    end
    self:SetHighLight(ix)
  end
end

function SettingItemGrid:SetHighLight(idx)
  local type = 0
  local data = self.m_CurData[idx]
  if itemCfg[self.config.ruleid] then
    type = itemCfg[self.config.ruleid].item
  end
  local children = self.widgets.list:getChildren()
  for i = 1, #children do
    local item = children[i]
    local selected = item:getChild("selected")
    local selecttag2 = item:getChild("selecttag2")
    local index = item:getCustomData()
    if type == 0 then
      if selected then
        selected:setVisible(index == idx)
      end
    elseif (type == 1 or type == 2) and index == idx then
      local bv = false
      if data.value then
        bv = true
      end
      if selecttag2 then
        selecttag2:setVisible(bv)
      end
    end
  end
end

function SettingItemGrid:PreviewBackGroundMusic(optionId)
  local musicid = 0
  if 0 < optionId then
    musicid = ClientCurGame:getRuleOptionVal(GMRULE_BGMUSICMODE)
  end
  if 0 < musicid then
    local path = string.format("sounds/music/bgm%d.ogg", musicid)
    GetMusicManager():PlayMusic(path, false)
  else
    GetMusicManager():StopMusic()
  end
end

function SettingItemGrid:Refresh()
  if self.root and self.config then
    local num = 0
    self.m_CurData = {}
    if self.config.ruleid == GMRULE_BGMUSICMODE then
      self.m_CurData = self.config.optionIds
    elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankIcon then
      self.m_CurData = self.config.optionIds
    else
      self.m_CurData = self.config:getValue(self.param.teamid)
    end
    if not next(self.m_CurData) then
      if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
        self.m_CurData = {
          {itemid = 0},
          {itemid = 0},
          {itemid = 0},
          {itemid = 0},
          {itemid = 0}
        }
      else
        self.m_CurData = {
          {itemid = 0}
        }
      end
    end
    num = #self.m_CurData
    if self.widgets.list and itemCfg[self.config.ruleid] then
      self.widgets.list:setSelectionMode(itemCfg[self.config.ruleid].list)
    else
      self.widgets.list:setSelectionMode(0)
    end
    self.widgets.list:setNumItems(num)
    self:CheckOperEnable()
    local row = math.floor(num / 4)
    if row < num / 4 then
      row = row + 1
    end
    local height = 112
    if self.config.oper == true then
      height = 130
      self.widgets.list:setColumnGap(20)
    else
      self.widgets.list:setColumnGap(self.gap or 24)
    end
    local h = row * height
    if 0 < row then
      h = h + (row - 1) * self.widgets.list:getLineGap()
    end
    self.widgets.list:setHeight(h)
    if self.parent and self.parent.ResetListHeight then
      self.parent:ResetListHeight(false)
      if self.parent.param and self.parent.param.isLastItem and self.config.ruleid ~= GameBaseSettingUtils.RuleId.GameRankIcon and self.config.ruleid ~= GMRULE_BGMUSICMODE then
        self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_ScrollToBottom)
      end
    end
    self.m_gotoview = nil
  end
end

function SettingItemGrid:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.GameSetting_RefreshGrid] = function(eventName, param)
      if self.m_gotoview then
        self.config:setValue({})
        self:Refresh()
      end
    end,
    [GameBaseSettingUIDef.common.GameSetting_BranchOper] = function(eventName, param)
      if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
        self.config.oper = param.isSelected
        self:Refresh()
      end
    end
  }
  return switch
end

function SettingItemGrid:CheckOperEnable()
  if self.config.ruleid == GameBaseSettingUtils.RuleId.PlayerEquip then
    local has = false
    for i = 1, #self.m_CurData do
      local data = self.m_CurData[i]
      if data.itemid ~= 0 then
        has = true
      end
    end
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_BranchOperEnable, has)
  end
end
