local VarlibPreviewCtrl = Class("VarlibPreviewCtrl", ClassList.UIBaseCtrl)

function VarlibPreviewCtrl:Create(param)
  return ClassList.VarlibPreviewCtrl.new(param)
end

function VarlibPreviewCtrl:Init(param)
  self.super:Init(param)
  self.m_menucfg = {
    {
      icon = "ui://ugc_visualcode/menu_rename",
      itype = 1
    },
    {
      icon = "ui://ugc_visualcode/menu_preview",
      itype = 2
    },
    {
      icon = "ui://ugc_visualcode/menu_delete",
      itype = 3
    },
    {
      icon = "ui://ugc_visualcode/menu_wiki",
      itype = 4
    }
  }
  self.m_selectData = {}
  self.luaBlock = nil
  self.blockWikiRoot = nil
end

function VarlibPreviewCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
end

function VarlibPreviewCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.OPEN_VARLIST_MENU] = function(eventName, param)
      self:OnOpenVarlistMenu(param)
    end,
    [VisualCodeDef.msg.CLICK_BEGIN] = function()
      self:OnOpenVarlistMenu({visible = false})
    end
  }
  return switch
end

function VarlibPreviewCtrl:Refresh()
end

function VarlibPreviewCtrl:OnOpenVarlistMenu(param)
  if param.visible then
    local x = param.pos.x
    local y = param.pos.y
    local vardata = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(param.varID)
    self.m_selectData = vardata
    if param then
      self.luaBlock = param.luaBlock
      self.blockWikiRoot = param.blockWikiRoot
    end
    self:SetMenuVisible(true, x, y)
  else
    self:SetMenuVisible(false)
  end
  self:SetPreviewVisible(false)
end

function VarlibPreviewCtrl:Reset()
  self.super:Reset()
  self.luaBlock = nil
  self.blockWikiRoot = nil
end

function VarlibPreviewCtrl:OnRemove()
  self:UnRegisterEvent()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VarlibPreviewCtrl:RegisterEvent()
  self._msgHandler:regByEventTab(self._EventList)
  self.evKeyPreviewclose = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.previewclose, UIEventType_Click, function(obj, context)
    self:SetPreviewVisible(false)
  end)
  self.m_renders = {}
  self.m_renders.menulist = FuiRegCallBack(self.view.widgets.menulist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnMenuRenderer then
      self:OnMenuRenderer(comp, idx, obj)
    end
  end)
  self.m_renders.previewlist = FuiRegCallBack(self.view.widgets.previewlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnPreviewItemRenderer then
      self:OnPreviewItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys = {}
  self.m_eventkeys.menulist = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.menulist, UIEventType_ClickItem, function(obj, context)
    if self.OnMenuClick then
      self:OnMenuClick(obj, context)
    end
  end)
  self.view.widgets.menulist:setNumItems(#self.m_menucfg)
end

function VarlibPreviewCtrl:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.previewclose, self.evKeyPreviewclose)
  for k, v in pairs(self.m_renders) do
    FuiUnRegCallBack(self.view.widgets[k], v)
  end
  for k, v in pairs(self.m_eventkeys) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets[k], v)
  end
  self.m_renders = {}
  self.m_eventkeys = {}
end

function VarlibPreviewCtrl:OnMenuRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    if self.m_menucfg[idx] then
      item:setCustomData(idx)
      local icon = item:getChild("bg")
      if icon then
        icon:setURL(self.m_menucfg[idx].icon)
      end
    end
  end
end

function VarlibPreviewCtrl:OnMenuClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if ix == 1 then
      local param = {
        type = VisualCodeDef.customType.VAR,
        allowChangeType = false,
        isEdit = true,
        name = self.m_selectData.name,
        id = self.m_selectData.id,
        iscloud = self.m_selectData.iscloud,
        def = self.m_selectData.def,
        varType = GetInst("VisualCodeSelectorVarlibData"):GetVarEditIndex(self.m_selectData.checktype),
        scope = self.m_selectData.scope and 2 or 1
      }
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, param)
    elseif ix == 2 then
      self:SetPreviewVisible(true)
    elseif ix == 3 then
      local id = self.m_selectData.id
      local delTable = {
        id = self.m_selectData.id,
        isstring = self.m_selectData.isstring
      }
      local data = GetInst("VCVariableMgr"):GetVarReferWorkspaceList(id)
      if data and 0 < #data then
        local param = {
          info = data,
          callBack = function(param)
            self:DeleteVarLib(delTable)
          end
        }
        GetInst("VisualCodeInterface"):OpenUI("deleteFunctionTip", "miniui/miniworld/ugc_visualcode", "deleteFunctionTipAutoGen", param)
      else
        local param = {
          text = GetS(15012),
          callBack = function(param)
            self:DeleteVarLib(delTable)
          end
        }
        GetInst("VisualCodeInterface"):OpenConfirmTip(param)
      end
    elseif ix == 4 then
      self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_BLOCK_WIKI_VIEW, {
        luaBlock = self.luaBlock,
        blockWikiRoot = self.blockWikiRoot
      })
    end
  end
  self:SetMenuVisible(false)
end

function VarlibPreviewCtrl:DeleteVarLib(delData)
  local uuid = GetInst("VCVariableMgr"):GetCurModPacketUUID()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(uuid)
  if SSLibVar then
    if not SSLibVar:DelVar(delData.id) then
      return
    end
    local wid = CurWorld:getOWID()
    SSLibVar:Save(wid)
    self:ProcessReportStringVar(delData)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.DELETE_CUSTOM_VAR, {
      varID = delData.id
    })
  end
end

function VarlibPreviewCtrl:SetMenuVisible(bshow, x, y)
  self.view.widgets.menu:setVisible(bshow)
  if bshow then
    self.view.widgets.menu:setPosition(x - 45, y - 80)
  else
    self.m_selectData = nil
    self.luaBlock = nil
    self.blockWikiRoot = nil
  end
end

function VarlibPreviewCtrl:SetPreviewVisible(bshow)
  self.view.widgets.preview:setVisible(bshow)
  if bshow and self.m_selectData then
    self.view.widgets.previewtitle:setText(self.m_selectData.name)
    if self.m_selectData.checktype then
      local itype = self.m_selectData.checktype
      if itype == 32 then
        itype = 68
      end
      self.view.widgets.previewicon:setURL("ui://ugc_visualcode/icon_var_" .. itype .. "1")
    end
    local height = 120
    if type(self.m_selectData.def) == "table" then
      local num = #self.m_selectData.def
      if 5 < num then
        height = (27 < num and 27 or num) * 24
      end
      self.view.widgets.previewlist:setHeight(height)
      self.view.widgets.previewlist:setNumItems(num)
    else
      self.view.widgets.previewlist:setHeight(height)
      self.view.widgets.previewlist:setNumItems(1)
    end
  end
end

function VarlibPreviewCtrl:OnPreviewItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    local itype = 0
    local num = item:getChild("number")
    if self.m_selectData.checktype >= 61 and self.m_selectData.checktype <= 70 or self.m_selectData.checktype == 18 or self.m_selectData.checktype == 32 then
      num:setText(tostring(idx))
      if 1 > self.m_selectData.showicon then
        itype = 0
      else
        itype = 1
      end
    else
      num:setText(GetS(15006))
      if 1 > self.m_selectData.showicon then
        itype = 2
      else
        itype = 3
      end
    end
    local ctrl = item:getController("type")
    ctrl:setSelectedIndex(itype)
    local name = item:getChild("name")
    local typename = type(self.m_selectData.def)
    if typename == "table" then
      local def = self.m_selectData.def[idx]
      if def ~= nil then
        if self.m_selectData.showicon == 0 then
          if type(def) == "boolean" then
            name:setText(def and GetS(13072) or GetS(13073))
          else
            name:setText(tostring(def))
          end
        elseif 1 <= self.m_selectData.showicon then
          local icon = item:getChild("icon")
          GetInst("UGCCommon"):RefItemIcon(icon, self.m_selectData.showicon, def)
          local str, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectData.showicon, def)
          if str then
            name:setText(str)
          else
            name:setText("")
          end
        end
      else
        name:setText(GetS(15014))
      end
    elseif typename == "nil" then
      name:setText(GetS(15014))
    elseif self.m_selectData.showicon == 0 then
      if type(self.m_selectData.def) == "boolean" then
        name:setText(self.m_selectData.def and GetS(13072) or GetS(13073))
      else
        name:setText(tostring(self.m_selectData.def))
      end
    elseif 1 <= self.m_selectData.showicon then
      local icon = item:getChild("icon")
      GetInst("UGCCommon"):RefItemIcon(icon, self.m_selectData.showicon, self.m_selectData.def)
      local str, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectData.showicon, self.m_selectData.def)
      if str then
        name:setText(str)
      else
        name:setText("")
      end
    end
  end
end

function VarlibPreviewCtrl:isVisible()
  return self.view.widgets.menu:isVisible()
end

function VarlibPreviewCtrl:ProcessReportStringVar(varData)
  if not varData or not varData.isstring then
    return
  end
  local libvarid = varData.id
  if libvarid and ScriptSupportReport and ScriptSupportReport.SyncLibvarSetString then
    ScriptSupportReport:SyncLibvarSetString(libvarid, nil)
  end
end
