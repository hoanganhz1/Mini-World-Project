local VisualCodeEventListView = ClassEx("VisualCodeEventListView")

function VisualCodeEventListView:Create(param)
  return ClassList.VisualCodeEventListView.new(param)
end

function VisualCodeEventListView:Init(param)
  self.root = param.root
  self._msgHandler = GetInst("VisualCodeMsgHandler")
end

function VisualCodeEventListView:InitView(model)
  self.model = model
  self.widgets = {}
  self.widgets.list = self.root:getChild("list")
  self.widgets.bgMask = self.root:getChild("bgMask")
  self.widgets.addBtn = self.root:getChild("addBtn")
  self.widgets.eventMask = self.root:getChild("eventMask")
  self.widgets.eventMenu = self.root:getChild("eventMenu")
  self.widgets.opBtnRename = self.root:getChildByPath("eventMenu.rename")
  self.widgets.opBtnCopy = self.root:getChildByPath("eventMenu.copy")
  self.widgets.opBtnShow = self.root:getChildByPath("eventMenu.show")
  self.widgets.opBtnDelete = self.root:getChildByPath("eventMenu.delete")
  self.widgets.opBtnSave = self.root:getChildByPath("eventMenu.save")
  self.root:setVisible(true)
end

function VisualCodeEventListView:SetShowName(name, workspacename)
  self.widgets.showName:setText(workspacename)
end

function VisualCodeEventListView:SwitchStatus(switch)
end

function VisualCodeEventListView:Visible(visible)
  self.root:setVisible(visible)
end

function VisualCodeEventListView:updateStatus(status)
  local listController = self.root:getController("status")
  listController:setSelectedIndex(status)
end

function VisualCodeEventListView:EventListRender(data, item, isCurWrokSpace)
  if not data then
    return
  end
  local obj = tolua.cast(item, "miniui.GButton")
  obj:setCustomData(data)
  local indent = obj:getChild("indent")
  if indent then
    if data.isWorkspace then
      indent:setWidth(0)
    else
      indent:setWidth(48)
    end
  end
  local bg = obj:getChild("bg")
  if bg then
    if data.isWorkspace then
      if isCurWrokSpace then
        bg:setColor({
          r = 0,
          g = 0,
          b = 0
        })
        bg:setAlpha(0.3)
      else
        bg:setColor({
          r = 28,
          g = 34,
          b = 61
        })
        bg:setAlpha(0)
      end
    else
      bg:setColor({
        r = 0,
        g = 0,
        b = 0
      })
      bg:setAlpha(0.3)
    end
  end
  local nameNode = obj:getChild("name")
  if nameNode and data.name then
    nameNode:setText(data.name)
    local txtField = tolua.cast(nameNode, "miniui.GTextField")
    txtField:setAutoSize(1)
    local width = nameNode:getWidth()
    local maxWidth = 222
    if data.isWorkspace then
      maxWidth = 270
    end
    if width > maxWidth then
      nameNode:setWidth(maxWidth)
      txtField:setAutoSize(0)
    end
    nameNode:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    if data.isWorkspace then
      if isCurWrokSpace then
        if data.activate then
          nameNode:setAlpha(1)
        else
          nameNode:setAlpha(0.5)
        end
      elseif data.activate then
        nameNode:setAlpha(0.7)
      else
        nameNode:setAlpha(0.4)
      end
    elseif data.switch then
      nameNode:setAlpha(1)
    else
      nameNode:setAlpha(0.5)
    end
  end
  local disableBtn = obj:getChild("disableBtn")
  if disableBtn then
    if obj.disableBtnKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(disableBtn, obj.disableBtnKey)
      obj.disableBtnKey = nil
    end
    obj.disableBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(disableBtn, UIEventType_Click, function(obj, context)
      context:stopPropagation()
      if self.SwidthClick then
        self:SwidthClick(data.isWorkspace, data.id)
      end
    end)
    if data.isWorkspace then
      disableBtn:setSelected(data.activate)
    else
      disableBtn:setSelected(data.switch)
    end
  end
  local visibleBtn = obj:getChild("visibleBtn")
  if visibleBtn then
    if data.isWorkspace then
      visibleBtn:setVisible(not data.visible)
    else
      visibleBtn:setVisible(false)
    end
  end
  local operBtn = obj:getChild("operBtn")
  if obj.operBtnKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(operBtn, obj.operBtnKey)
    obj.operBtnKey = nil
  end
  obj.operBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(operBtn, UIEventType_TouchBegin, function(obj, context)
    if self.ShowMenuList then
      self:ShowMenuList(operBtn, data)
    end
    context:stopPropagation()
  end)
  local selectBtn = obj:getChild("selectBtn")
  if obj.selectBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(selectBtn, obj.selectBtn)
    obj.selectBtn = nil
  end
  obj.selectBtn = GetInst("MiniUIEventDispatcher"):addEventListener(selectBtn, UIEventType_Click, function(obj, context)
    if self.NodeClick then
      self:NodeClick(data)
    end
  end)
  if obj.selectRightBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(selectBtn, obj.selectRightBtn)
    obj.selectRightBtn = nil
  end
  obj.selectRightBtn = GetInst("MiniUIEventDispatcher"):addEventListener(selectBtn, UIEventType_TouchBegin, function(obj, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      if self.ShowMenuList then
        self:ShowMenuList(operBtn, data)
      end
      context:stopPropagation()
    end
  end)
end

function VisualCodeEventListView:ShowTreeList(dataList, noScroll)
  self.widgets.list:setNumItems(#dataList)
  local selectIdx
  for i = 1, #dataList do
    local curWorkSpaceId = self.model:GetCurWorkSpaceId()
    if dataList[i].isWorkspace and curWorkSpaceId == dataList[i].id then
      local childnum = 0
      for j = i + 1, #dataList do
        if dataList[j].isWorkspace then
          break
        end
        childnum = childnum + 1
      end
      if 0 < childnum then
        if childnum < 6 then
          selectIdx = i + childnum - 1
        else
          selectIdx = i
        end
      else
        selectIdx = i - 1
      end
    end
  end
  if selectIdx and noScroll ~= true then
    local children = self.widgets.list:getChildren()
    if selectIdx <= #children then
      self.widgets.list:scrollToView(selectIdx, true)
    end
  end
end

function VisualCodeEventListView:RefreshCell(data)
  local children = self.widgets.list:getChildren()
  for i = 1, #children do
    local item = children[i]
    if item then
      local itemData = item:getCustomData()
      if itemData and data and itemData.id == data.id then
        self:EventListRender(data, item, false)
      end
    end
  end
end

function VisualCodeEventListView:RefreshChoose(id)
end

function VisualCodeEventListView:ShowMenuList(btn, data)
  if data and self.widgets.eventMenu then
    self.widgets.eventMenu:setVisible(true)
    if btn then
      local width = self.widgets.eventMenu:getWidth()
      local height = self.widgets.eventMenu:getHeight()
      local screenHeight = GetScreenHeight()
      local parent = btn:getParent()
      local pos = {x = 0, y = 0}
      local obj = btn
      if parent then
        obj = parent
      end
      pos = obj:localToGlobal({x = 0, y = 0})
      pos.x = pos.x + obj:getWidth() - width
      if pos.y + height > screenHeight - 20 then
        pos.y = pos.y + obj:getHeight() - height
      end
      self.widgets.eventMenu:setPosition(pos.x, pos.y)
    end
    local controller = self.widgets.eventMenu:getController("c1")
    if controller then
      local bShow = false
      if data.isWorkspace and AccountManager:getUin() < 10000 then
        bShow = true
      end
      if data.isWorkspace then
        controller:setSelectedIndex(bShow and 1 or 0)
      else
        controller:setSelectedIndex(2)
      end
      if self.widgets.opBtnShow and bShow then
        if data.visible then
          self.widgets.opBtnShow:setTitle(GetS(12572))
          self.widgets.opBtnShow:setIcon("ui://ugc_visualcode/icon_operate_hide")
        else
          self.widgets.opBtnShow:setTitle(GetS(12573))
          self.widgets.opBtnShow:setIcon("ui://ugc_visualcode/icon_operate_show")
        end
      end
    end
    self.widgets.eventMenu.data = data
  end
  if self.widgets.eventMask then
    self.widgets.eventMask:setVisible(true)
  end
end

function VisualCodeEventListView:HideMenuList()
  if self.widgets.eventMenu then
    self.widgets.eventMenu:setVisible(false)
  end
  if self.widgets.eventMask then
    self.widgets.eventMask:setVisible(false)
  end
end

function VisualCodeEventListView:SwidthClick(isWorkspace, id)
  if isWorkspace then
    local workSpaceId = id
    self._msgHandler:dispatcher(VisualCodeDef.msg.SWITCH_WORKSPACE, {workSpaceId = workSpaceId})
  else
    local blockId = id
    self._msgHandler:dispatcher(VisualCodeDef.msg.SWITCH_BLOCK, {blockId = blockId})
  end
end

function VisualCodeEventListView:VisibleClick(data)
  local workSpaceId = data.id
  local visible = data.visible
  if data.uin ~= AccountManager:getUin() and not data.visible then
    ShowGameTips(GetS(300351))
    return
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.VISIBLE_WORKSPACE, {workSpaceId = workSpaceId, visible = visible})
  self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
  self:HideMenuList()
end

function VisualCodeEventListView:NodeClick(data)
  local isWorkspace = data.isWorkspace
  local id = data.id
  if isWorkspace then
    if data.uin ~= AccountManager:getUin() and not data.visible then
      ShowGameTips(GetS(300351))
      return
    end
    local curWorkSpaceId = self.model:GetCurWorkSpaceId()
    if curWorkSpaceId == id then
      local bShrink = self.model:GetShrink()
      self.model:SetShrink(not bShrink)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
    else
      self.model:SetShrink(false)
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
        executeFunc = function()
          self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
          GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(id)
          self.model:LoadActorWorkSpaces()
          self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        end,
        revokeFunc = function()
          self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
          GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(curWorkSpaceId)
          self.model:LoadActorWorkSpaces()
          self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        end
      }))
      cmdList:Commit()
    end
  else
    local children = self.widgets.list:getChildren()
    for i = 1, #children do
      local item = children[i]
      if item then
        local itemData = item:getCustomData()
        local name = item:getChild("name")
        if itemData and not itemData.isWorkspace then
          if id == itemData.id then
            name:setColor({
              r = 38,
              g = 128,
              b = 236
            })
          else
            name:setColor({
              r = 255,
              g = 255,
              b = 255
            })
          end
        end
      end
    end
    local screenHeight = GetScreenHeight()
    if UIFrameMgr and UIFrameMgr.GetScreenScale then
      local fScale = UIFrameMgr:GetScreenScale()
      screenHeight = screenHeight / fScale
    end
    self._msgHandler:dispatcher(VisualCodeDef.msg.FORCE_BLOCK, {
      blockId = id,
      widthMoveAnimation = true,
      offset = {
        x = 0,
        y = -screenHeight * 0.34
      }
    })
  end
end

function VisualCodeEventListView:RenameClick(id, isWorkspace, name)
  local vcCreater = GetInst("VisualCodeCreater")
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local paramCfg = MainWorkspace:GetBlockById(id)
  local param = {
    maxCharLen = 30,
    oldText = name,
    callBack = function(text)
      if not isWorkspace then
        if paramCfg and paramCfg.blockType == VSBlockType.Function then
          if text ~= name and not GetInst("VCFunctionMgr"):CanUseFuntionName(text) then
            ShowGameTips(GetS(300188))
            return false
          end
          if text == name then
            return true
          end
          GetInst("VisualCodeUIHelper"):RefreshBlockName(id, text)
          self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_CUSTOM_BLOCK_NAME, {blockId = id, newName = text})
          return true
        end
        if text ~= name then
          MainWorkspace:SetBlockExtraParam(id, VisualCodeDef.ExtraParamKey.Name, text)
          if paramCfg and paramCfg.blockType == VSBlockType.TriggerBlock then
            local refCfg = MainWorkspace:GetTriggerRefers(id) or {}
            for i = 1, #refCfg do
              for j = 1, #refCfg[i].args do
                local block = vcCreater:GetLuaNode(refCfg[i].args[j])
                if block.RefreshData then
                  block:RefreshData()
                end
              end
            end
          end
          GetInst("VisualCodeUIHelper"):RefreshBlockName(id, text)
          self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
        end
      elseif text ~= name then
        local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
        local workSpaceId = id
        actor:SetWorkspaceName(workSpaceId, text)
        actor:Save()
        GetInst("VisualCodeUIHelper"):RefreshBlockName(id)
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_GUIDE_NAME)
      end
      return true
    end
  }
  if paramCfg and paramCfg.blockType == VSBlockType.Function then
    param.emptyTips = GetS(300189)
  end
  GetInst("UGCCommon"):InputTextView(param)
  self:HideMenuList()
end

function VisualCodeEventListView:DeleteClick(data)
  if not data.isWorkspace then
    local blockId = data.id
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(blockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
    cmdList:Commit()
    self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
  else
    if data.uin ~= AccountManager:getUin() and not data.visible then
      ShowGameTips(GetS(300351))
      return
    end
    local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
    if actor then
      local num = actor:GetWorkspaceCount()
      local count = 0
      local legalCount = 0
      local hasOther = false
      for i = 1, num do
        local workSpaceId = actor:GetWorkspaceByIndex(i).id
        if not actor:IsInDeletedWorkspaceIds(workSpaceId) then
          count = count + 1
          local wrokSpaceInfo = self.model:GetWorkSpaceInfo(workSpaceId)
          if wrokSpaceInfo.uin == AccountManager:getUin() then
            legalCount = legalCount + 1
          else
            hasOther = true
            if wrokSpaceInfo.visible then
              legalCount = legalCount + 1
            end
          end
        end
      end
      if count == 1 then
        ShowGameTips(GetS(300273))
        self:HideMenuList()
        return
      end
      if hasOther and legalCount == 1 then
        ShowGameTips(GetS(300255))
        self:HideMenuList()
        return
      end
    end
    local param = {
      text = GetS(60063) .. data.name,
      callBack = function()
        self:DeleteWorkSpace(data.id)
      end,
      rightTextColor = {
        r = 255,
        g = 255,
        b = 255
      }
    }
    GetInst("VisualCodeInterface"):OpenConfirmTip(param)
  end
  self:HideMenuList()
end

function VisualCodeEventListView:DeleteWorkSpace(workSpaceId)
  local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
  local nextWorkSpaceId
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if workSpaceId == MainWorkspace:GetId() then
    nextWorkSpaceId = GetInst("VisualCodeUIHelper"):ChooseNextWorkSapceId(workSpaceId)
  end
  local countNum = 0
  local blockCountNum = 0
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      print("AddBranchCmd deleteworkspace", workSpaceId)
      if nextWorkSpaceId then
        GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
        GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
        self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
        GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(nextWorkSpaceId)
        self.model:LoadActorWorkSpaces()
        self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
      end
      countNum, blockCountNum = GetInst("VisualCodeInfoManager"):GetActorEventAndBlockCount(actor:GetId(), workSpaceId)
      if not actor:DeleteWorkspace(workSpaceId) then
        print("DeleteActorWorkSapce not ok!" .. workSpaceId)
      end
      GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), workSpaceId, nil)
      if not nextWorkSpaceId then
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
      GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(workSpaceId)
      GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPOPERATION", "DeleteGroup", "click")
    end,
    revokeFunc = function()
      print("AddBranchCmd RevertDeleteWorkspace", workSpaceId)
      if not actor:RevertDeleteWorkspace(workSpaceId) then
        print("RevertDeleteWorkspace not ok!" .. workSpaceId)
      end
      GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), workSpaceId, countNum, blockCountNum)
      if not nextWorkSpaceId then
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
      else
        self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
        GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(workSpaceId)
        self.model:LoadActorWorkSpaces()
        self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
    end
  }))
  cmdList:Commit()
end

function VisualCodeEventListView:CopyClick(data)
  if not data.isWorkspace then
    local blockId = data.id
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local blockData = MainWorkspace:GetBlockById(blockId)
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
    if blockData and luaBlock then
      local pos = cc.pAdd(luaBlock:GetPosition(), {x = 100, y = 100})
      local gPos = luaBlock:GetParent():localToGlobal(pos)
      local cfg = blockData:ToTable()
      local param = {
        gPos = gPos,
        blockCfgTab = {
          blockData = {cfg}
        }
      }
      self._msgHandler:dispatcher(VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK, param)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
    end
  else
    if not uin ~= AccountManager:getUin() and not data.visible then
      ShowGameTips(GetS(300351))
      return
    end
    local workSpaceId = data.id
    local countNum = 0
    local blockCountNum = 0
    local copyWorkSpaceId
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
    cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
      executeFunc = function()
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        if workSpaceId == MainWorkspace:GetId() then
          GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
          GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
        end
        countNum, blockCountNum = GetInst("VisualCodeInfoManager"):GetActorEventAndBlockCount(actor:GetId(), workSpaceId)
        copyWorkSpaceId = actor:CopyWorkspace(workSpaceId).id
        GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), copyWorkSpaceId, countNum, blockCountNum)
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPOPERATION", "AddGroup", "click", {standby1 = "copy"})
        print("CopyWorkspace Ok!" .. copyWorkSpaceId)
      end,
      revokeFunc = function()
        if not actor:DeleteWorkspace(copyWorkSpaceId) then
          print("DeleteActorWorkSapce not ok!" .. copyWorkSpaceId)
        else
          GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), copyWorkSpaceId, nil)
          print("DeleteActorWorkSapce ok!" .. copyWorkSpaceId)
        end
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(copyWorkSpaceId)
      end
    }))
    cmdList:Commit()
  end
  self:HideMenuList()
end

function VisualCodeEventListView:SaveClick(data)
  local curWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if not data.isWorkspace then
  elseif data.id ~= curWorkspace.id then
    self.model:SetShrink(false)
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local curWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
      executeFunc = function()
        self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
        GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(data.id)
        self.model:LoadActorWorkSpaces()
        self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
      end,
      revokeFunc = function()
        self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
        GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(curWorkspace.id)
        self.model:LoadActorWorkSpaces()
        self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
        self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
      end
    }))
    cmdList:Commit()
  end
  local data = GetInst("VisualCodeDataManager"):CreateTempData()
  if #data.blockData > 0 then
    local cfg = {
      version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()),
      uin = AccountManager:getUin(),
      isUITemp = false
    }
    local saveData = {}
    saveData.block = data
    saveData.msg = cfg
    self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_SAVETEMP_PREIVIEW, {saveData = saveData})
  else
    ShowGameTips("\231\167\175\230\156\168\228\184\186\231\169\186|")
  end
  self:HideMenuList()
end
