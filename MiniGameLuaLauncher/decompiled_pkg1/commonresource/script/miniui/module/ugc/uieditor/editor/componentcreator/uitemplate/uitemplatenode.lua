local UITemplateNode = ClassEx("UITemplateNode", ClassList.UIEditorBaseNode)

function UITemplateNode:Init(param)
  self:InitData(param)
  self:InitUI()
end

function UITemplateNode:InitData(param)
  if not param then
    return
  end
  self.rootNode = param.root:getChild("uiTemplate")
  local ugcRemote = UGCGetInst("UGCRemoteConfig")
  local uiTempleteSwitch = ugcRemote:GetConfigByKey(ugcRemote.uiTempleteSwitch)
  self.uiTemplete = ugcRemote:GetConfigByKey(ugcRemote.uiTemplete)
  if uiTempleteSwitch then
    self.isShowAllTemp = check_apiid_ver_conditions(uiTempleteSwitch, false)
  else
    self.isShowAllTemp = false
  end
  self.officialTemplateData = nil
  self.data = {}
  self._IDNAME = {}
  self.curTemplateType = nil
end

function UITemplateNode:InitUI()
  self:registerMsg()
  self.eventKey = {}
  self.tmpList = self.rootNode:getChild("itemList")
  self.tmpList:setVirtual()
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.tmpList)
  self.menu = self.rootNode:getChild("menu")
  self.emptyClick = self.rootNode:getChild("emptyClick")
  self.eventKey.listRender = self:SetCallBack(self.tmpList, "GList.itemRenderer", function(comp, idx, obj)
    self:ItemRender(comp, idx, obj)
  end)
  self.btnOfficial = self.rootNode:getChild("btnOfficial")
  self.btnSelf = self.rootNode:getChild("btnSelf")
  local iconUnSelect = self.btnOfficial:getChild("icon_unsel")
  if iconUnSelect then
    iconUnSelect:setURL("ui://UIEditor/icon_official")
  end
  local iconSelect = self.btnOfficial:getChild("icon_sel")
  if iconSelect then
    iconSelect:setURL("ui://UIEditor/icon_official_chhoose")
  end
  local title = self.btnOfficial:getChild("title")
  title:setText(GetS(6032))
  iconUnSelect = self.btnSelf:getChild("icon_unsel")
  if iconUnSelect then
    iconUnSelect:setURL("ui://UIEditor/icon_defined")
  end
  iconSelect = self.btnSelf:getChild("icon_sel")
  if iconSelect then
    iconSelect:setURL("ui://UIEditor/icon_defined_choose")
  end
  title = self.btnSelf:getChild("title")
  title:setText(GetS(15030))
  self:AddEventListener(self.btnOfficial, UIEventType_Click, function(this)
    self:SetListType(UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL)
  end, 101)
  self:AddEventListener(self.btnSelf, UIEventType_Click, function(this)
    self:SetListType(UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE)
  end, 101)
  self:InitMenu()
  self.rootNode:setVisible(false)
end

function UITemplateNode:InitMenu()
  self.menu:setVisible(false)
  self.emptyClick:setVisible(false)
  self.btnDelete = self.menu:getChild("btnDelete")
  self.btnReName = self.menu:getChild("btnReName")
  self:AddEventListener(self.btnDelete, UIEventType_Click, function(this)
    self:CloseMenu()
    if self.curTemplateType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL and self.menuObj then
      local param = {
        text = GetS(100973),
        callBack = function()
          self:OnButtonDeleteSure()
        end
      }
      GetInst("VisualCodeInterface"):OpenConfirmTip(param)
    end
  end, 101)
  self:AddEventListener(self.btnReName, UIEventType_Click, function(this)
    self:CloseMenu()
    if self.curTemplateType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL and self.menuObj then
      local input = self.menuObj:getChild("nameInbput")
      local name = self.menuObj:getChild("name")
      if input and name then
        name:setVisible(false)
        input:setText(name:getText())
        input:setVisible(true)
        input:setFocus(true)
      end
    end
  end, 101)
  local pos = self.rootNode:globalToLocal({x = 0, y = 0})
  self.emptyClick:setPosition(pos.x, pos.y)
  self:AddEventListener(self.emptyClick, UIEventType_TouchBegin, function(_self, context)
    self:CloseMenu()
  end)
end

function UITemplateNode:OnButtonDeleteSure()
  if self.menuObj then
    local uuid = self.menuObj:getCustomData()
    GetInst("UIEditorModelManager"):delTemplateModel(uuid)
    self:RefreshList()
  end
end

function UITemplateNode:OpenMenu(position, obj)
  if self.curTemplateType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    self.emptyClick:setVisible(true)
    self.menu:setVisible(true)
    local pos = self.rootNode:globalToLocal(position)
    self.menu:setPosition(pos.x, pos.y)
    self.menuObj = obj
  end
end

function UITemplateNode:CloseMenu()
  self.emptyClick:setVisible(false)
  self.menu:setVisible(false)
end

function UITemplateNode:LoadOfficialTemplateData()
  if not self.officialTemplateData and self.uiTemplete then
    self.officialTemplateData = {}
    local nowVersion = GetClientInfo():clientVersion()
    for index, cfg in ipairs(self.uiTemplete) do
      if self.isShowAllTemp then
        table.insert(self.officialTemplateData, UgcDeepCopy(cfg))
      elseif cfg.open == 1 and nowVersion >= GetClientInfo():clientVersionFromStr(cfg.version) then
        table.insert(self.officialTemplateData, UgcDeepCopy(cfg))
      end
    end
    if self.data then
      table.sort(self.data, function(a, b)
        return a.index > b.index
      end)
    end
  end
  self.data = self.officialTemplateData
end

function UITemplateNode:LoadSelfTemplateData()
  self.data = GetInst("UIEditorModelManager"):getTemplateModel()
  if self.data then
    table.sort(self.data, function(a, b)
      return a.data.modifyTime > b.data.modifyTime
    end)
  end
end

function UITemplateNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.snap_shoot_template] = function(eventName, param)
      self.isNeedRefresh = true
    end
  }
  return switch
end

function UITemplateNode:SetListType(listType)
  if self.curTemplateType == listType then
    return
  end
  if listType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    self.btnOfficial:setSelected(true)
    self.btnSelf:setSelected(false)
  else
    self.btnOfficial:setSelected(false)
    self.btnSelf:setSelected(true)
  end
  self.curTemplateType = listType
  self:RefreshList()
end

function UITemplateNode:RefreshList()
  if self.curTemplateType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    self:LoadOfficialTemplateData()
  elseif self.curTemplateType == UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE then
    self:LoadSelfTemplateData()
  end
  self.selectNode = nil
  if self.data then
    self.tmpList:setNumItems(#self.data)
  end
end

function UITemplateNode:ItemRender(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local name = item:getChild("name")
  local icon = item:getChild("icon")
  local nameInbput = item:getChild("nameInbput")
  local index = idx + 1
  local data = self.data[index]
  if data then
    if not item:getCustomData() then
      self:AddItemEvent(item, nameInbput)
    end
    if self.curTemplateType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
      if name then
        name:setText(data.name or "")
      end
      self:DownLoadImg(data, icon)
      item:setCustomData(data)
      self:DownLoadTemplateData(data)
    else
      local nameTxt = data:getName()
      local uuid = data:getUiid()
      if nameTxt and name then
        name:setText(nameTxt)
      end
      self._IDNAME[uuid] = nameTxt
      local img = data:getPicPath()
      if icon and img and gFunc_isFileExist(img) then
        icon:setIcon(img)
      else
        icon:setIcon("ui/mobile/texture0/bigtex/cjk_tydt02.png")
      end
      item:setCustomData(uuid)
    end
  end
end

local TouchState = {
  None = 1,
  Begin = 2,
  LongTouch = 3,
  Click = 4,
  RightClick = 5,
  VerticalMove = 6,
  HorizontalMove = 7
}
local start_pos = {x = 0, y = 0}
local offset = {x = 0, y = 0}

function UITemplateNode:AddItemEvent(item, nameInbput)
  self:AddEventListener(item, UIEventType_TouchBegin, cc.handler(self, function(_self, context)
    _self.touchState = TouchState.Begin
    context:captureTouch()
    start_pos = context:getInput():getPosition()
    _self:CloseMenu()
    _self:OnCustomParamToughBegin(item, context)
    local pos = item:globalToLocal(start_pos)
    offset.x = pos.x / 248
    offset.y = pos.y / 224
    if offset.y > 1 then
      offset.y = 1
    end
    if offset.x > 1 then
      offset.x = 1
    end
  end))
  self:AddEventListener(item, UIEventType_TouchMove, function(context)
    local cur_pos = context:getInput():getPosition()
    local deltaX = math.abs(cur_pos.x - start_pos.x)
    local deltaY = math.abs(cur_pos.y - start_pos.y)
    if self.touchState == TouchState.Begin then
      if 15 < deltaY then
        self:UnRegisterTouchBeginUpdate()
        self.touchState = TouchState.VerticalMove
      end
      if 15 < deltaX then
        if self:IsExitProject(item) then
          self.touchState = TouchState.HorizontalMove
          self:UnRegisterTouchBeginUpdate()
          self:ItemClick(item)
          self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
          if offset then
            local model = GetInst("UIEditorModelManager"):getCurOpenModel()
            if model then
              local curNode = model:getCurrentNodeData()
              if curNode and curNode.pComponentNode and curNode.pComponentNode.rootNode then
                local size = curNode.pComponentNode.rootNode:getSize()
                offset = {
                  x = size.width * offset.x,
                  y = size.height * offset.y
                }
              end
            end
          end
        else
          self.touchState = TouchState.VerticalMove
          local data = item:getCustomData()
          self:DownLoadTemplateData(data)
        end
      end
    elseif self.touchState == TouchState.HorizontalMove then
      self:UpdateMoveTouch(cur_pos)
    end
  end)
  self:AddEventListener(item, UIEventType_TouchEnd, cc.handler(self, function(_self, context)
    if _self.touchState == TouchState.Begin then
      _self:OnCustomParamToughEnd(item, context)
    elseif _self.touchState == TouchState.HorizontalMove then
      local model = GetInst("UIEditorModelManager"):getCurOpenModel()
      if model then
        local curNode = model:getCurrentNodeData()
        if curNode then
          curNode.pComponentNode:CalGlobalRect()
          self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok)
        end
      end
    end
  end))
  self:AddEventListener(nameInbput, UIEventType_KeyReturn, function(this, context)
    if self.curTemplateType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL and self.menuObj then
      local input = self.menuObj:getChild("nameInbput")
      input:setFocus(false)
    end
  end)
  self:AddEventListener(nameInbput, UIEventType_LostFocus, function(this, context)
    self:OnRename(this, context)
  end)
end

function UITemplateNode:CreateDragComponent(pos, path)
  if self.dragComponent then
    local icon = self.dragComponent:getChild("icon")
    icon:setURL(path)
    return
  end
  local node = UIPackage:createObject("UIEditor", "itemDrag")
  self.dragComponent = tolua.cast(node, "miniui.GButton")
  self.dragComponent:setSelected(false)
  local icon = self.dragComponent:getChild("icon")
  icon:setURL(path)
  self.rootNode:getParent():addChild(self.dragComponent)
  self:SetDragComponentPos(pos)
end

function UITemplateNode:DestroyDragComponent()
  if self.dragComponent then
    self.dragComponent:removeFromParent()
    self.dragComponent = nil
  end
end

function UITemplateNode:SetDragComponentPos(gPos)
  if self.dragComponent then
    local pos = self.rootNode:getParent():globalToLocal(gPos)
    self.dragComponent:setPosition(pos.x, pos.y)
    local scale = GetInst("UIEditorInfo"):GetCanvasScale()
    self.dragComponent:setScale(scale, scale)
  end
end

function UITemplateNode:OnRename(text, context)
  if self.curTemplateType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL and self.menuObj then
    local input = self.menuObj:getChild("nameInbput")
    local name = self.menuObj:getChild("name")
    local uiid = self.menuObj:getCustomData()
    if input and name and uiid then
      name:setVisible(true)
      input:setVisible(false)
      local nameText = input:getText()
      if nameText ~= "" then
        GetInst("UIEditorModelManager"):changeTempName(uiid, nameText)
        name:setText(nameText)
      end
    end
  end
end

function UITemplateNode:OnCustomParamToughBegin(obj, context)
  if GetClientInfo():isMobile() then
    self:UnRegisterTouchBeginUpdate()
    if obj and context then
      self:RegisterTouchBeginUpdate(obj, context:getInput():getPosition())
    end
  end
end

function UITemplateNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function UITemplateNode:RegisterTouchBeginUpdate(uiNode, position)
  if not uiNode then
    return
  end
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    if not uiNode then
      self:UnRegisterTouchBeginUpdate()
      return
    end
    dtime = dtime + 0.1
    if 0.5 < dtime then
      self:UnRegisterTouchBeginUpdate()
      self.touchState = TouchState.LongTouch
      self:OpenMenu(position, uiNode)
    end
  end, 0.1, -1, 0.1, false)
end

function UITemplateNode:OnCustomParamToughEnd(obj, context)
  if GetClientInfo():isPC() and obj then
    self.touchState = TouchState.RightClick
    local isRightClick = context:getInput():getButton() == 1
    if isRightClick then
      self:OpenMenu(context:getInput():getPosition(), obj)
      return
    end
  end
  self:UnRegisterTouchBeginUpdate()
  self.touchState = TouchState.Click
  self:ItemClick(obj)
end

function UITemplateNode:UpdateMoveTouch(cur_pos)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  if model then
    local curNode = model:getCurrentNodeData()
    if curNode and curNode.pComponentNode and curNode.pComponentNode.rootNode then
      local parent = curNode.pComponentNode.rootNode:getParent()
      if parent then
        local pos = parent:globalToLocal(cur_pos)
        local pivot = parent:getPivot()
        local size = parent:getSize()
        pos.x = pos.x + size.width * pivot.x
        pos.y = pos.y + size.height * pivot.y
        if offset then
          pos.x = pos.x - offset.x
          pos.y = pos.y - offset.y
        end
        curNode:SetPositionX(pos.x)
        curNode:SetPositionY(pos.y)
        curNode.pComponentNode:setPosition(pos.x, pos.y)
        curNode.pComponentNode:changeSelPos()
        return
      end
    end
  end
end

function UITemplateNode:IsExitProject(obj)
  if self.curTemplateType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    local cfg = obj:getCustomData()
    local path = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. cfg.id .. "/"
    local fileName = "project.proj"
    local filePath = path .. fileName
    if gFunc_isStdioFileExist(filePath) then
      return true
    else
      return false
    end
  end
  return true
end

function UITemplateNode:GetImagePath(item)
  local data = item:getCustomData()
  if self.curTemplateType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    return UIEditorDef.TEMPLATE_OFFICIAL_PATH .. data.id .. "/showPic.png"
  else
    return UIEditorDef.TEMPLATE_USER_PATH .. data .. "/showPic.png_"
  end
end

function UITemplateNode:ItemClick(obj)
  if self.curTemplateType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    local data = obj:getCustomData()
    self:DownLoadTemplateData(data, function(cfg)
      local param = {}
      param.id = cfg.id
      param.isOfficial = true
      param.isAddToRoot = UIEditorDef.UINODE_IS_ADDTOROOT
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_add_template_node_ctl, param)
      GetInst("UIEditorFunction"):AddNodeStandReportEvent("\230\168\161\230\157\191_\229\174\152\230\150\185_" .. cfg.name)
    end)
  else
    local uuid = obj:getCustomData()
    local param = {}
    param.id = uuid
    param.isOfficial = false
    param.isAddToRoot = UIEditorDef.UINODE_IS_ADDTOROOT
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_add_template_node_ctl, param)
    if uuid and self._IDNAME[uuid] then
      GetInst("UIEditorFunction"):AddNodeStandReportEvent("\230\168\161\230\157\191_\232\135\170\229\174\154\228\185\137_" .. self._IDNAME[uuid])
    end
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
end

function UITemplateNode:DownLoadImg(cfg, icon)
  local path = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. cfg.id .. "/"
  local fileName = "showPic.png"
  local filePath = path .. fileName
  icon:setCustomData(cfg.id)
  if gFunc_isStdioFileExist(filePath) then
    icon:setURL(filePath)
  else
    icon:setIcon("ui/mobile/texture0/bigtex/cjk_tydt02.png")
    self.imgDownTaskList = self.imgDownTaskList or {}
    if self.imgDownTaskList[filePath] then
      return
    end
    self.imgDownTaskList[filePath] = {icon = icon}
    GetInst("ResourceDataManager"):AddCommonDownloadQueue(path, fileName, cfg.imgUrl, false, {
      id = cfg.id
    }, function(val, item)
      if item then
        local fp = item.path .. item.fileName
        if val == 0 then
          local task = self.imgDownTaskList[fp]
          self.imgDownTaskList[fp] = nil
          if task and not tolua.isnull(task.icon) and item.extra.id == task.icon:getCustomData() and item.extra.id ~= nil then
            icon:setURL(fp)
          end
        else
          self.imgDownTaskList[fp] = nil
        end
      end
    end)
  end
end

function UITemplateNode:DownLoadTemplateData(cfg, callback)
  if not cfg then
    return
  end
  local path = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. cfg.id .. "/"
  local fileName = "project.proj"
  local filePath = path .. fileName
  if gFunc_isStdioFileExist(filePath) then
    if callback then
      callback(cfg)
    end
  else
    self.projectDownTaskList = self.projectDownTaskList or {}
    if self.projectDownTaskList[filePath] then
      return
    end
    self.projectDownTaskList[filePath] = cfg
    
    local function unzipFn(val, item)
      if val == 0 then
        CSOWorld:unzipFile2StdioDir(item.path .. cfg.id .. ".zip", item.path)
        gFunc_deleteStdioFile(item.path .. cfg.id .. ".zip")
        GetInst("UIEditorModelManager"):LoadOfficial(cfg.id)
        if item.extra.callback and self.projectDownTaskList[filePath] then
          item.extra.callback(item.extra.cfg)
        end
      end
      self.projectDownTaskList[filePath] = nil
    end
    
    GetInst("ResourceDataManager"):AddCommonDownloadQueue(path, cfg.id .. ".zip", cfg.url, false, {callback = callback, cfg = cfg}, unzipFn)
  end
end

function UITemplateNode:OnRemove()
  self.imgDownTaskList = {}
  self.projectDownTaskList = {}
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
  self.curTemplateType = nil
end

function UITemplateNode:OnHide()
  self.rootNode:setVisible(false)
end

function UITemplateNode:OnShow()
  self.rootNode:setVisible(true)
  if self.curTemplateType == nil then
    self:SetListType(UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL)
  end
  if self.isNeedRefresh then
    self:RefreshList()
  end
end
