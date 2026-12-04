local AIEditorSelectorLeftBoardList = ClassEx("AIEditorSelectorLeftBoardList")
local DataConfig
DataConfig = {
  [AIDefine.selectorResource.broadcast] = {
    title = GetS(300197),
    nodatacontr = 0,
    menuenable = true,
    GetData = function(_)
      local ori_table = GetInst("VCCustomMsgMgr"):GetMsgList()
      return ori_table and copy_table(ori_table) or {}
    end,
    showaddbtn = true,
    CheckData = function(_, data)
      if not next(data) then
        local newdata = {}
        table.insert(newdata, {
          isadd = true,
          name = GetS(1062) .. GetS(300197)
        })
        return newdata
      end
      return data
    end,
    OnRename = function(_, this, name)
      for i = 1, #this.m_Data do
        local broadcastData = this.m_Data[i]
        if broadcastData and broadcastData.name == name then
          ShowGameTips(GetS(300191))
          return false
        end
      end
      if this.m_SelectNode then
        local idx = this.m_SelectNode:getCustomData()
        if this.m_Data[idx] then
          this.m_Data[idx].name = name
          GetInst("VCCustomMsgMgr"):ModifyMsgName(this.m_Data[idx].id, name)
          GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.RENAME_BROADCAST, {
            id = this.m_Data[idx].id
          })
        end
      end
      this:UpdatePageView(#this.m_Data)
    end,
    OnDelete = function(_, this)
      if this.m_SelectNode then
        local idx = this.m_SelectNode:getCustomData()
        if this.m_Data[idx] then
          local id = this.m_Data[idx].id
          GetInst("VCCustomMsgMgr"):DeleteMsg(id)
          table.remove(this.m_Data, idx)
          if DataConfig[this.m_selectlib].CheckData then
            this.m_Data = DataConfig[this.m_selectlib]:CheckData(this.m_Data)
          end
          GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.DELETE_BROADCAST, {id = id})
        end
      end
      this:UpdatePageView(#this.m_Data)
      this.widgets.mainlist:setSelectedIndex(-1)
    end
  }
}

function AIEditorSelectorLeftBoardList:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self:LinkUI()
  self.m_Data = {}
end

function AIEditorSelectorLeftBoardList:OnShow(param, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self:RegisterEvent()
  if isInit then
    self.m_comdata = param
    self:SetCurSelectType(param.itype)
  end
end

function AIEditorSelectorLeftBoardList:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
end

function AIEditorSelectorLeftBoardList:OnRemove()
end

function AIEditorSelectorLeftBoardList:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  local frame = self.mainPanel:getChild("boardlist")
  self.widgets.mainlist = frame:getChild("boardlist")
  self.widgets.addBtn = frame:getChild("add")
end

function AIEditorSelectorLeftBoardList:GetResult()
  return self.result
end

function AIEditorSelectorLeftBoardList:RegisterEvent()
  self.evKeyAddBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addBtn, UIEventType_Click, function(obj, context)
    self:OnCreateBoradCastClick(context)
  end)
  self.m_renders = FuiRegCallBack(self.widgets.mainlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainlist, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
end

function AIEditorSelectorLeftBoardList:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addBtn, self.evKeyAddBtn)
  if self.m_renders then
    FuiUnRegCallBack(self.widgets.mainlist, self.m_renders)
  end
  if self.m_eventkeys then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mainlist, self.m_eventkeys)
  end
  self.m_renders = nil
  self.m_eventkeys = nil
end

function AIEditorSelectorLeftBoardList:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    if self.m_Data[idx] then
      local curController = item:getController("c1")
      if self.m_Data[idx].isadd then
        local title = item:getChild("addtext")
        if title and self.m_Data[idx].name then
          title:setText(self.m_Data[idx].name)
        end
        curController:setSelectedIndex(1)
      else
        local title = item:getChild("title")
        if title and self.m_Data[idx].name then
          title:setText(self.m_Data[idx].name)
        end
        curController:setSelectedIndex(0)
        local menu = item:getChild("menu")
        if menu then
          menu:setVisible(DataConfig[self.m_selectlib].menuenable or false)
          if not DataConfig[self.m_selectlib].menuenable then
            return
          end
          if menu.click_cb_key then
            GetInst("MiniUIEventDispatcher"):removeEventListener(menu, menu.click_cb_key)
            menu.click_cb_key = nil
          end
          menu.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(menu, UIEventType_Click, function(obj, context)
            context:stopPropagation()
            local parent = obj:getParent()
            if parent then
              local tmdata = parent:getCustomData()
              local pos = context:getInput():getPosition()
              self.m_SelectNode = parent
              GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SHOW_SELECTOR_BOARDCAST_ITEMMENU, {
                pos = context:getInput():getPosition()
              })
            end
          end)
        end
      end
    end
  end
end

function AIEditorSelectorLeftBoardList:OnItemClick(obj, context)
  local paramList
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if self.m_Data[ix] and self.m_Data[ix].isadd then
      self:OnCreateBoradCastClick()
      return
    end
    if self.m_Data[ix] then
      if self.m_comdata.defaultValue == self.m_Data[ix].id then
        paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = ""
        }
      else
        paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = self.m_Data[ix].id
        }
      end
    end
  elseif self.m_comdata.defaultValue then
    paramList = {
      paramid = self.m_comdata.paramId,
      valuetype = self.m_comdata.valueType,
      value = self.m_comdata.defaultValue
    }
  end
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftBoardList:OnCreateBoradCastClick(context)
  if #self.m_Data == 1 and self.m_Data[1].isadd then
    self.m_Data = {}
    self.widgets.mainlist:setSelectedIndex(-1)
  end
  local param = {
    type = AIDefine.customType.MESSAGE,
    isNew = true
  }
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SHOW_CUSTOM_VIEW, param)
end

function AIEditorSelectorLeftBoardList:OnBroadcastEditClick()
  if self.m_SelectNode then
    local idx = self.m_SelectNode:getCustomData()
    if self.m_Data[idx] then
      local params = {
        type = AIDefine.customType.MESSAGE,
        id = self.m_Data[idx].id
      }
      GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SHOW_CUSTOM_VIEW, params)
    end
  end
end

function AIEditorSelectorLeftBoardList:OpenTriggerObjMenu(type, y, data)
  self.widgets.menu:setVisible(true)
  if y < 10 then
    y = 10
  end
  if 590 < y then
    y = 590
  end
  self.widgets.menu:setPosition(38, y)
end

function AIEditorSelectorLeftBoardList:DelBroad(context)
  self.widgets.menu:setVisible(false)
end

function AIEditorSelectorLeftBoardList:RenameBroad(context)
  self.widgets.menu:setVisible(false)
end

function AIEditorSelectorLeftBoardList:UpdatePageView(itemcount)
  if itemcount then
    if 0 < itemcount then
      self.widgets.mainlist:setVirtual()
    end
    self.widgets.mainlist:setNumItems(itemcount)
  end
end

function AIEditorSelectorLeftBoardList:SetCurSelectType(itype)
  if not itype or not DataConfig[itype] then
    return
  end
  self.m_selectlib = itype
  self.widgets.addBtn:setVisible(DataConfig[itype].showaddbtn)
  local frame = self.mainPanel:getChild("boardlist")
  local title = frame:getChild("title")
  if title then
    title:setText(DataConfig[itype].title)
  end
  self.m_Data = DataConfig[itype]:GetData()
  if DataConfig[self.m_selectlib].CheckData then
    self.m_Data = DataConfig[self.m_selectlib]:CheckData(self.m_Data)
  end
  local desc = self.mainPanel:getChild("notitle")
  if #self.m_Data == 0 then
    desc:setText(DataConfig[itype].nodatadesc or "")
    desc:setVisible(true)
  else
    desc:setVisible(false)
  end
  self:UpdatePageView(#self.m_Data)
  if self.m_comdata.defaultValue then
    for i = 1, #self.m_Data do
      if self.m_Data[i].id == self.m_comdata.defaultValue then
        self.widgets.mainlist:setSelectedIndex(i - 1)
        return
      end
    end
  else
    self.widgets.mainlist:setSelectedIndex(-1)
  end
end

function AIEditorSelectorLeftBoardList:IsVisible()
  return self.mainPanel:isVisible()
end

function AIEditorSelectorLeftBoardList:OnBroadcastRename(param)
  if self.m_SelectNode then
    local idx = self.m_SelectNode:getCustomData()
    if self.m_Data[idx] then
      local param = {
        maxCharLen = 30,
        emptyTips = GetS(300189)
      }
      param.oldText = self.m_Data[idx].name
      
      function param.callBack(text)
        if DataConfig[self.m_selectlib].OnRename then
          DataConfig[self.m_selectlib]:OnRename(self, text)
        end
      end
      
      GetInst("UGCCommon"):InputTextView(param)
    end
  end
end

function AIEditorSelectorLeftBoardList:OnBroadcastDelete(param)
  if self.m_SelectNode then
    local idx = self.m_SelectNode:getCustomData()
    if self.m_Data[idx] then
      local param = {
        text = GetS(60063) .. (self.m_Data[idx].name or ""),
        callBack = function()
          if DataConfig[self.m_selectlib].OnDelete then
            DataConfig[self.m_selectlib]:OnDelete(self)
          end
        end
      }
      GetInst("VisualCodeInterface"):OpenConfirmTip(param)
    end
  end
end

function AIEditorSelectorLeftBoardList:OnBroadcastCreate(param)
  if param and param.msg and param.name then
    table.insert(self.m_Data, param.msg)
    self:UpdatePageView(#self.m_Data)
  end
end

function AIEditorSelectorLeftBoardList:OnBroadcastEdit(param)
  if param and param.id and param.msg then
    for i = 1, #self.m_Data do
      if self.m_Data[i].id == param.id then
        self.m_Data[i] = param.msg
        self:UpdatePageView(#self.m_Data)
        break
      end
    end
  end
end
