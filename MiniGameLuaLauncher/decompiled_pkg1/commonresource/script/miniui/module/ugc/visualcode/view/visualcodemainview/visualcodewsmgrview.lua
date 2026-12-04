local VisualCodeWSMgrView = ClassEx("VisualCodeWSMgrView")

function VisualCodeWSMgrView:Create(param)
  return ClassList.VisualCodeWSMgrView.new(param)
end

function VisualCodeWSMgrView:Init(param)
  self.root = param.root
  self:InitView()
  self:InitConfig()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.m_Data = {}
  self.m_SelectIx = {}
  self.data = {}
  self.data.iconBig = 48
  self.data.iconSmall = 40
  self.data.titleHigh = 11
  self.data.titleLow = 24
end

function VisualCodeWSMgrView:InitConfig()
  self.ActorNameCfg = {
    {
      key = "game",
      title = GetS(300344),
      GetActorName = function()
        return GetS(13051)
      end,
      itype = -1,
      actortype = VisualCodeDef.ActorType.Global
    },
    {
      key = "coustomui",
      title = "UI",
      GetActorName = function(uuid)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.customui, uuid)
      end,
      itype = VisualCodeDef.selectorResource.customui,
      actortype = VisualCodeDef.ActorType.UI
    },
    {
      key = "block",
      title = GetS(3931),
      GetActorName = function(id)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.block, id)
      end,
      itype = VisualCodeDef.selectorResource.block,
      checktype = 2,
      actortype = VisualCodeDef.ActorType.Block
    },
    {
      key = "actor",
      title = GetS(3932),
      GetActorName = function(id)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.creature, id)
      end,
      itype = VisualCodeDef.selectorResource.creature,
      checktype = 3,
      actortype = VisualCodeDef.ActorType.Actor
    },
    {
      key = "item",
      title = GetS(3933),
      GetActorName = function(id)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.item, id)
      end,
      itype = VisualCodeDef.selectorResource.item,
      checktype = 4,
      actortype = VisualCodeDef.ActorType.Item
    },
    {
      key = "craft",
      title = GetS(1231),
      GetActorName = function(id)
        local def = DefMgr:getCraftingDef(id)
        if def then
          local resultdef = DefMgr:getItemDef(def.ResultID)
          return resultdef and resultdef.Name or ""
        end
        return ""
      end,
      itype = VisualCodeDef.selectorResource.item,
      GetOrginid = function(id)
        return id
      end,
      checktype = 5,
      actortype = VisualCodeDef.ActorType.Craft,
      GetIconID = function(id)
        local def = DefMgr:getCraftingDef(id)
        return def and def.ResultID or id
      end
    },
    {
      key = "furnace",
      title = GetS(1230),
      GetActorName = function(id)
        local furnacedef = DefMgr:getFurnaceDef(id)
        if furnacedef then
          local mdef = DefMgr:getItemDef(furnacedef.MaterialID)
          return mdef and mdef.Name or ""
        end
        return ""
      end,
      GetIconID = function(id)
        local def = DefMgr:getFurnaceDef(id)
        return def and def.MaterialID or id
      end,
      itype = VisualCodeDef.selectorResource.item,
      GetOrginid = function(id)
        return id
      end,
      checktype = 6,
      actortype = VisualCodeDef.ActorType.Furnace
    },
    {
      key = "plot",
      title = GetS(11006),
      GetActorName = function(id)
        local def = ModMgr:tryGetNpcPlotDef(id)
        return def and def.Name or ""
      end,
      GetIconID = function(id)
        local def = ModMgr:tryGetNpcPlotDef(id)
        return def and def.InteractID ~= 0 and def.InteractID or id
      end,
      itype = VisualCodeDef.selectorResource.creature,
      GetOrginid = function(id)
        return id
      end,
      checktype = 7,
      actortype = VisualCodeDef.ActorType.Plot
    },
    {
      key = "status",
      title = GetS(34606),
      GetActorName = function(id)
        return GetInst("VisualCodeDataManager"):GetResoureName(VisualCodeDef.selectorResource.buff, id)
      end,
      itype = VisualCodeDef.selectorResource.buff,
      checktype = 8,
      actortype = VisualCodeDef.ActorType.Status
    }
  }
end

function VisualCodeWSMgrView:OnRefresh()
  local data = GetInst("VisualCodeInfoManager"):GetActorInfos()
  self.m_Data = {}
  local TmpData = {}
  local index = 0
  local uin = WorldMgr and WorldMgr:getWorldOwnerUin() or AccountManager:getUin()
  for i = 1, #self.ActorNameCfg do
    local cfg = self.ActorNameCfg[i]
    local addtitle = false
    for k, v in pairs(data) do
      local badd = true
      local ix = string.find(k, cfg.key)
      if ix then
        local id
        local rkey = k
        if v.packageUUID and v.packageUUID ~= "" then
          local l = string.sub(rkey, 1, 2)
          if l == "p_" then
            rkey = string.sub(rkey, 3)
          end
        end
        local sstype = ScriptSupportSetting:nameToType(rkey)
        local pkgname = ""
        if sstype.require then
          local key, pluginid = next(sstype.require)
          id = pluginid
          if v.packageUUID and v.packageUUID ~= "" and key ~= "coustomuiid" then
            local gamemod = ModMgr:getMapModByUUID(v.packageUUID)
            if gamemod then
              pkgname = gamemod:GetName()
              badd = gamemod:getEnableFlag()
              badd = badd and (gamemod:GetOpenedit() or gamemod:GetAuthorUin() == uin)
              badd = badd and not gamemod:getIsDefDiscard(cfg.checktype, id, 3)
              if badd then
                id = SSClassMainManager:TransfomOrigin2Current(v.packageUUID, string.sub(key, 1, -3), id)
                if id == 0 then
                  badd = false
                end
              end
            else
              badd = false
            end
          end
        end
        local wsname = cfg.GetActorName(id)
        if wsname and badd then
          if not addtitle then
            addtitle = true
            index = index + 1
            TmpData[index] = {
              title = cfg.title,
              data = {}
            }
          end
          if pkgname ~= "" and not string.find(wsname, pkgname) then
            wsname = wsname .. "_" .. pkgname
          end
          local tmp = {
            key = cfg.key,
            id = cfg.GetOrginid and cfg.GetOrginid(id) or id,
            actorname = wsname,
            eventcount = v.totalEventCount or 0,
            itype = cfg.itype,
            packageUUID = v.packageUUID,
            actorType = cfg.actortype,
            actorDefType = "",
            actorId = k,
            curtime = v.createtime or 0,
            iconid = cfg.GetIconID and cfg.GetIconID(id) or id
          }
          tmp.actorDefType = self:GetDefIdByCfg(tmp)
          table.insert(TmpData[index].data, tmp)
        end
      end
    end
  end
  for key, value in pairs(TmpData) do
    table.insert(self.m_Data, {
      title = value.title
    })
    table.sort(value.data, function(a, b)
      return a.curtime < b.curtime
    end)
    for i = 1, #value.data do
      table.insert(self.m_Data, value.data[i])
    end
  end
  if #self.m_Data > 0 then
    self.widgets.listview:setNumItems(#self.m_Data)
    self:GotoItemID()
  else
    self:SetVisible(false)
  end
end

function VisualCodeWSMgrView:SetVisible(visible)
  self.root:setVisible(visible)
  if visible then
    self:OnRefresh()
  end
end

function VisualCodeWSMgrView:IsVisible()
  return self.root:isVisible()
end

function VisualCodeWSMgrView:OnReset()
end

function VisualCodeWSMgrView:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeWSMgrView:EventTab()
  local switch = {
    [VisualCodeDef.msg.REFRESH_WORKSPACEMGR_VIEW] = function(eventName, param)
      self:RefshItemInfo(param)
    end,
    [VisualCodeDef.msg.BLOCK_TEMPLETE_LIST_OPEND] = function()
      self:OnMaskClick()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK] = function()
      self:OnMaskClick()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK_PARAMS] = function()
      self:OnMaskClick()
    end,
    [VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS] = function()
      self:OnMaskClick()
    end,
    [VisualCodeDef.msg.NEW_BLOCK] = function()
      self:OnMaskClick()
    end,
    [VisualCodeDef.msg.PICK_UP_BLOCK] = function()
      self:OnMaskClick()
    end,
    [VisualCodeDef.msg.CLICK_EMPTY] = function(eventName, param)
      if param and param.from and param.from == "workspacemanager" then
      else
        self:OnMaskClick()
      end
    end
  }
  return switch
end

function VisualCodeWSMgrView:InitView()
  self.widgets = {}
  self.widgets.listview = self.root:getChild("list")
  self.widgets.listview:setVirtual()
  FuiRegEventAutoRecycle(self.widgets.listview, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegCallBack(self.widgets.listview, "GList.itemProvider", function(comp, index)
    return self:ListProvider(comp, index)
  end)
  self.m_renders = FuiRegCallBack(self.widgets.listview, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItembRenderer then
      self:OnItembRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.listview, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
  self.widgets.listMask = self.root:getChild("listMask")
  FuiRegEventAutoRecycle(self.widgets.listMask, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
end

function VisualCodeWSMgrView:OnMaskClick(obj, context)
  self:SetVisible(false)
end

function VisualCodeWSMgrView:ListProvider(comp, index)
  index = index + 1
  if self.m_Data[index].title then
    return "ui://ugc_visualcode/workspaceitemtitle"
  end
  return "ui://ugc_visualcode/workspaceitem"
end

function VisualCodeWSMgrView:OnItembRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    local title = item:getChild("title")
    if self.m_Data[idx].title then
      title:setText(self.m_Data[idx].title)
    else
      title:setText(self.m_Data[idx].actorname)
      local txtcount = item:getChild("icount")
      if self.m_Data[idx].eventcount > 0 then
        txtcount:setText(GetS(300272) .. ": " .. self.m_Data[idx].eventcount)
        title:setPosition(title:getPosition().x, self.data.titleHigh)
      else
        txtcount:setText("")
        title:setPosition(title:getPosition().x, self.data.titleLow)
      end
      local icon = item:getChild("actorIcon")
      if icon then
        if 0 < self.m_Data[idx].itype then
          icon:setWidth(self.data.iconBig)
          icon:setHeight(self.data.iconBig)
          if self.m_Data[idx].actorType == VisualCodeDef.ActorType.Plot then
            local def = ModMgr:tryGetNpcPlotDef(self.m_Data[idx].id)
            if def then
              local defIcon = def.Icon
              local pos = string.find(defIcon, "_")
              if pos == nil then
                MiniuiSetItemIcon(200, icon)
              else
                local plotId = string.sub(defIcon, pos + 1, -1)
                if plotId then
                  if string.find(defIcon, "mob") then
                    GetInst("UGCCommon"):RefItemIcon(icon, VisualCodeDef.selectorResource.creature, tonumber(plotId))
                  else
                    GetInst("UGCCommon"):RefItemIcon(icon, VisualCodeDef.selectorResource.item, tonumber(plotId))
                  end
                end
              end
            end
          else
            GetInst("UGCCommon"):RefItemIcon(icon, self.m_Data[idx].itype, self.m_Data[idx].iconid)
          end
        else
          icon:setWidth(self.data.iconSmall)
          icon:setHeight(self.data.iconSmall)
          icon:setIcon("ui://ugc_visualcode/icon_globalactor")
        end
        if self.m_Data[idx].key ~= "game" then
          icon:setMaskTexture("miniui/miniworld/skin_mask.png")
        end
      end
    end
  end
end

function VisualCodeWSMgrView:OnItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local ix = item:getCustomData()
  if not (ix and self.m_Data[ix]) or self.m_Data[ix].title then
  else
    self:SelectActor(ix, self.m_Data[ix])
    self.m_SelectIx = ix
  end
end

function VisualCodeWSMgrView:SelectActor(ix, data, chooseWorkSapceId)
  if self.m_SelectIx == ix then
    return
  end
  self:_CloseCurSelectActor()
  local fromId, actorClass
  if data.key ~= "game" and data.key ~= "coustomui" then
    fromId = 3
  end
  if data.key ~= "game" and data.key ~= "coustomui" then
    actorClass = data.key
  end
  local uiid
  if data.key == "coustomui" then
    uiid = data.id
  end
  local param = {
    fromId = fromId,
    actorClass = actorClass,
    actorDefId = data.id,
    actorDefType = self:GetDefIdByCfg(data),
    actorName = data.actorname,
    packageUUID = data.packageUUID,
    actorType = data.actorType,
    uiid = uiid,
    chooseWorkSapceId = chooseWorkSapceId,
    callback = function()
    end
  }
  self:_ChangeSelectActor(param)
end

function VisualCodeWSMgrView:SelectActorByActorId(actorId, chooseWorkSapceId)
  self:OnRefresh()
  for i = 1, #self.m_Data do
    local data = self.m_Data[i]
    if data.actorId == actorId then
      self:SelectActor(i, self.m_Data[i], chooseWorkSapceId)
      self.m_SelectIx = i
      return
    end
  end
end

function VisualCodeWSMgrView:_CloseCurSelectActor()
  GetInst("VisualCodeInterface"):SwitchOpenStatus(true)
end

function VisualCodeWSMgrView:_ChangeSelectActor(param)
  GetInst("VisualCodeInterface"):ChangeActor(param)
  GetInst("BlockRefsMgr"):ChangeActor(param)
end

function VisualCodeWSMgrView:GotoItemID(actorid)
  local actorid = actorid or GetInst("VisualCodeUIHelper"):GetVCActorId()
  local index = -1
  for i = 1, #self.m_Data do
    if not self.m_Data[i].title then
      local ix = string.find(actorid, self.m_Data[i].key)
      if ix and self.m_Data[i].actorId == actorid then
        index = i - 1
        break
      end
    end
  end
  self.widgets.listview:setSelectedIndex(index)
end

function VisualCodeWSMgrView:GetDefIdByCfg(data)
  local actorDefId = ""
  if data.id and data.key and data.key == "item" then
    local itemDef = ItemDefCsv:get(data.id)
    if itemDef then
      actorDefId = itemDef.Type
    end
  end
  return actorDefId
end
