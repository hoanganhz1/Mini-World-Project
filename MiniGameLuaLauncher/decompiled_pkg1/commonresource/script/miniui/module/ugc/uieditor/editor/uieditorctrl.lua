local UIEditorCtrl = ClassEx("UIEditorCtrl")

function UIEditorCtrl:Init(param)
  self.UIEditorCmdManager = ClassList.UIEditorCmdManager.new()
  GetInst("UIEditorInfo"):SetEditorCtrl(self)
  GetInst("UIEditorInfo"):SetCmdManager(self.UIEditorCmdManager)
  self.editorNode = param.uiEditorNode
  self.uiid = param.uiid
  self.msgHandler = self.editorNode.msgHandler
  self.isEnable = true
  self.editorMode = UIEditorDef.UIEDITOR_STATUS.normal
  self.model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self.calSideTimer = nil
  self.beginDragData = nil
end

function UIEditorCtrl:OnExit()
  self.UIEditorCmdManager = nil
end

function UIEditorCtrl:getEModel()
  return self.model
end

function UIEditorCtrl:setEnable(val)
  self.isEnable = val
end

function UIEditorCtrl:changeMode(mode)
  self.editorMode = mode
end

function UIEditorCtrl:GetMsgHandler()
  return self.msgHandler
end

function UIEditorCtrl:registerMsg()
  self.evenTab = self:DoMsgHandler()
  self.msgHandler:regByEventTab(self.evenTab)
end

function UIEditorCtrl:unRegisterMsg()
  if self.evenTab then
    self.msgHandler:unregByEventTab(self.evenTab)
    self.evenTab = nil
  end
end

function UIEditorCtrl:DoMsgHandler(eventName, param)
  local rootNode = self.editorNode
  local model = self.model
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_object] = function(eventName, param)
      self:ChangeChooseNode(param or {})
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step1] = function(eventName, param)
      if param.extra and param.extra.gPos then
        local curNode = model:getCurrentNodeData()
        if curNode and curNode.pComponentNode and curNode.pComponentNode.rootNode then
          local parent = curNode.pComponentNode.rootNode:getParent()
          if parent then
            param.midPos = parent:globalToLocal(param.extra.gPos)
          end
        end
      end
      local params = self:CreateCmdCommParam()
      params.param = param
      local cmd = ClassList.UIEditorCmdAdd.new(params)
      self:ExecuteCmd(cmd)
    end,
    [UIEditorMsg.UIEDITOR_MSG.toggle_main_ui_side_step1] = function(eventName, param)
      local newStatus = GetInst("UIEditorInfo"):changeStatus()
      self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.toggle_main_ui_side_step2, newStatus)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_editor_mode] = function(eventName, param)
      GetInst("UIEditorInfo"):changeEditorModel(param)
      self:changeMode(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        param.x = param.x or curNode.attrs.x
        param.y = param.y or curNode.attrs.y
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          x = curNode.attrs.x,
          y = curNode.attrs.y
        }
        params.newData = {
          x = param.x,
          y = param.y
        }
        local cmd = ClassList.UIEditorCmdPos.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        param.width = param.width or curNode.attrs.width
        param.height = param.height or curNode.attrs.height
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          width = curNode.attrs.width,
          height = curNode.attrs.height
        }
        params.newData = {
          width = param.width,
          height = param.height
        }
        local cmd = ClassList.UIEditorCmdSize.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          scale = curNode.attrs.scale
        }
        params.newData = {scale = param}
        local cmd = ClassList.UIEditorCmdScale.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          name = curNode.name
        }
        params.newData = {name = param}
        local cmd = ClassList.UIEditorCmdName.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt_ctl] = function(eventName, param)
      if type(param) == "table" and param.nodeid then
        local editnode = model:getNodeById(param.nodeid)
        if editnode then
          local params = self:CreateCmdCommParam(param.nodeid)
          params.oldData = {
            text = editnode.attrs.text
          }
          params.newData = {
            text = param.content
          }
          local cmd = ClassList.UIEditorCmdText.new(params)
          self:ExecuteCmd(cmd)
        end
      else
        local curNode = model:getCurrentNodeData()
        if curNode then
          local params = self:CreateCmdCommParam(curNode.id)
          params.oldData = {
            text = curNode.attrs.text
          }
          params.newData = {text = param}
          local cmd = ClassList.UIEditorCmdText.new(params)
          self:ExecuteCmd(cmd)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          fontSize = curNode.attrs.fontSize
        }
        params.newData = {fontSize = param}
        local cmd = ClassList.UIEditorCmdFontSize.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_texture] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          resId = curNode.attrs.resId
        }
        params.newData = {
          resId = param.id
        }
        local cmd = ClassList.UIEditorCmdTexture.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          alpha = curNode.attrs.alpha
        }
        params.newData = {alpha = param}
        local cmdDrag = ClassList.UIEditorCmdAlpha.new(params)
        self:ExecuteCmd(cmdDrag)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          angle = curNode.attrs.angle
        }
        params.newData = {angle = param}
        local cmdDrag = ClassList.UIEditorCmdAngle.new(params)
        self:ExecuteCmd(cmdDrag)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        self.beginDragData = {
          angle = curNode.attrs.angle
        }
        self:SyncRelation(curNode)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_end] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          angle = curNode.attrs.angle
        }
        params.newData = {angle = param}
        if self.beginDragData and self.beginDragData.angle ~= nil then
          params.oldData.angle = self.beginDragData.angle
          self.beginDragData = nil
        end
        local cmdDrag = ClassList.UIEditorCmdAngle.new(params)
        self:ExecuteCmd(cmdDrag)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_visible_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam()
        params.oldData = {
          visible = curNode.attrs.visible
        }
        params.newData = {
          visible = param.visible
        }
        local cmd = ClassList.UIEditorCmdNodeVisible.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_align_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam()
        params.oldData = {
          horizontal = curNode.attrs.horizontalAlign,
          vertical = curNode.attrs.verticalAlign
        }
        params.newData = {
          horizontal = param.horizontal,
          vertical = param.vertical
        }
        local cmd = ClassList.UIEditorCmdTextAlign.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      local ignoreChooseNode = false
      if curNode and curNode.id ~= param.componentId then
        ignoreChooseNode = true
      end
      if param.componentId then
        curNode = model:getNodeById(param.componentId)
      end
      if curNode then
        local params = self:CreateCmdCommParam()
        params.oldData = {
          enableOutline = curNode.attrs.enableOutline,
          outlineColor = curNode.attrs.outlineColor,
          outlineSize = curNode.attrs.outlineSize,
          id = param.componentId
        }
        params.newData = {
          enableOutline = param.enableOutline,
          outlineColor = param.outlineColor,
          outlineSize = param.outlineSize,
          id = param.componentId
        }
        params.ignoreChooseNode = ignoreChooseNode
        local cmd = ClassList.UIEditorCmdTextOutline.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      local ignoreChooseNode = false
      if curNode and curNode.id ~= param.componentId then
        ignoreChooseNode = true
      end
      if param.componentId then
        curNode = model:getNodeById(param.componentId)
      end
      if curNode then
        local params = self:CreateCmdCommParam()
        params.oldData = {
          enableShadow = curNode.attrs.enableShadow,
          shadowColor = curNode.attrs.shadowColor,
          shadowOffsetAngle = curNode.attrs.shadowOffsetAngle,
          shadowOffsetLength = curNode.attrs.shadowOffsetLength,
          id = param.componentId
        }
        params.newData = {
          enableShadow = param.enableShadow,
          shadowColor = param.shadowColor,
          shadowOffsetAngle = param.shadowOffsetAngle,
          shadowOffsetLength = param.shadowOffsetLength,
          id = param.componentId
        }
        params.ignoreChooseNode = ignoreChooseNode
        local cmd = ClassList.UIEditorCmdTextShadow.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_node_pivot_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam()
        params.oldData = {
          pivotX = curNode.attrs.pivotX,
          pivotY = curNode.attrs.pivotY,
          x = curNode.attrs.x,
          y = curNode.attrs.y,
          selectIdx = param.selectIdx
        }
        params.newData = {
          pivotX = param.pivotX,
          pivotY = param.pivotY,
          x = param.x,
          y = param.y,
          selectIdx = param.selectIdx
        }
        local cmd = ClassList.UIEditorCmdNodePivot.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        curNode:SetRotation(param)
        curNode.pComponentNode:setRotation(param)
        curNode.pComponentNode:changeSelPos()
        self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle, param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_delete_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.deleteId = param
        local cmd = ClassList.UIEditorCmdDelete.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked_ctl] = function(eventName, param)
      local params = self:CreateCmdCommParam()
      local visible = not param.attrs.visible
      params.oldData = {
        id = param.id,
        uiType = param.uiType,
        visible = visible
      }
      params.newData = {
        id = param.id,
        uiType = param.uiType,
        visible = not visible
      }
      local cmd = ClassList.UIEditorCmdVisible.new(params)
      self:ExecuteCmd(cmd)
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_element_script] = function(eventName, param)
      if self.isTouchScript then
        return
      end
      self.isTouchScript = true
      self:addScriptLogic(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_custompic_ui] = function(eventName, param)
      self:OpenCustom(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_copy] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode and self.model:CopyNodeInfoToPasteboard() then
        local pasteData = self.model:GetPasteboardData()
        local parentId = curNode.parent.id
        if pasteData then
          local params = self:CreateCmdCommParam()
          params.pasteData = pasteData
          params.parentId = parentId
          local cmd = ClassList.UIEditorCmdOpPaste.new(params)
          self:ExecuteCmd(cmd)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      local nodeData = self.model:getCurrentNodeData()
      if nodeData then
        self.beginDragData = {
          x = nodeData.attrs.x,
          y = nodeData.attrs.y,
          width = nodeData.attrs.width,
          height = nodeData.attrs.height
        }
        self:SyncRelation(nodeData)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_move] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        curNode:SetPositionX(param.x)
        curNode:SetPositionY(param.y)
        curNode.pComponentNode:setPosition(param.x, param.y)
        curNode.pComponentNode:changeSelPos()
        self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos, param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          x = self.beginDragData.x,
          y = self.beginDragData.y
        }
        params.newData = {
          x = math.floor(param.x),
          y = math.floor(param.y)
        }
        local cmd = ClassList.UIEditorCmdPos.new(params)
        self:ExecuteCmd(cmd)
        self.beginDragData = nil
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      local nodeData = self.model:getCurrentNodeData()
      if nodeData then
        self.beginDragData = {
          x = nodeData.attrs.x,
          y = nodeData.attrs.y,
          width = nodeData.attrs.width,
          height = nodeData.attrs.height
        }
        self:SyncRelation(nodeData)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_move] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        curNode:SetWidth(param.width)
        curNode:SetHeight(param.height)
        curNode:SetPositionX(param.x)
        curNode:SetPositionY(param.y)
        curNode.pComponentNode:setSize(param.width, param.height)
        curNode.pComponentNode:setPosition(param.x, param.y)
        curNode.pComponentNode:changeSelPos()
        curNode:SyncToRelativePos()
        self:changeChildAttrBySizeChange()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if self.beginDragData and curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          x = self.beginDragData.x,
          y = self.beginDragData.y,
          width = self.beginDragData.width,
          height = self.beginDragData.height
        }
        params.newData = {
          x = curNode.attrs.x,
          y = curNode.attrs.y,
          width = curNode.attrs.width,
          height = curNode.attrs.height
        }
        local cmdDrag = ClassList.UIEditorCmdDrag.new(params)
        self:ExecuteCmd(cmdDrag)
        self.beginDragData = nil
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_name] = function(eventName, param)
      model:setProjectName(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_type] = function(eventName, param)
      model:setProjectUIType(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_open_show_mouse] = function(eventName, param)
      model:setOpenShowMouse(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_open_other_close_me] = function(eventName, param)
      model:setOpenOherCloseMe(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_layer] = function(eventName, param)
      model:setLayerLevel(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      local ignoreChooseNode = false
      if curNode and curNode.id ~= param.componentId then
        ignoreChooseNode = true
      end
      if param.componentId then
        curNode = model:getNodeById(param.componentId)
      end
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          color = curNode.attrs.color,
          color_hsb = table.clone(param.old_hsb),
          id = param.componentId
        }
        params.newData = {
          color = param.color,
          color_hsb = table.clone(param.color_hsb),
          id = param.componentId
        }
        params.ignoreChooseNode = ignoreChooseNode
        local cmd = ClassList.UIEditorCmdColor.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent] = function(eventName, param)
      local params = self:CreateCmdCommParam(param.moveUiid)
      local toUiid, newIndex, oldParentId, oldIndex = self.model:getChangeParentParam(param.moveUiid, param.toUiid, param.op)
      if toUiid then
        params.oldData = {parentId = oldParentId, index = oldIndex}
        params.newData = {parentId = toUiid, index = newIndex}
        local cmd = ClassList.UIEditorCmdChangeParent.new(params)
        self:ExecuteCmd(cmd)
      else
        self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent_ok, {
          moveUiid = param.moveUiid,
          toUiid = param.toUiid
        })
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          idx = 1,
          chooseIndex = curNode.attrs.relation[1]
        }
        params.newData = {idx = 1, chooseIndex = param}
        local cmd = ClassList.UIEditorCmdAlign.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          idx = 2,
          chooseIndex = curNode.attrs.relation[2]
        }
        params.newData = {idx = 2, chooseIndex = param}
        local cmd = ClassList.UIEditorCmdAlign.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale_type] = function(eventName, param)
      model:setSizeChangeMode(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_platform_show] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        curNode:SetPlatformShow(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_cut] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode and self.model:CopyNodeInfoToPasteboard() then
        local params = self:CreateCmdCommParam(curNode.id)
        params.deleteId = curNode.id
        local cmd = ClassList.UIEditorCmdDelete.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_copy] = function(eventName, param)
      self.model:CopyNodeInfoToPasteboard()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_paste] = function(eventName, param)
      local pasteData = self.model:GetPasteboardData()
      if pasteData then
        local params = self:CreateCmdCommParam()
        params.pasteData = pasteData
        params.parentId = pasteData.parentId
        local cmd = ClassList.UIEditorCmdOpPaste.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_copy_ctl] = function(eventName, param)
      local params = self:CreateCmdCommParam()
      params.stateIndex = param.stateIndex
      local cmd = ClassList.UIEditorCmdStateCopy.new(params)
      self:ExecuteCmd(cmd)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_delete] = function(eventName, param)
      local params = self:CreateCmdCommParam()
      params.deleteStateIndex = param.stateIndex
      local cmd = ClassList.UIEditorCmdStateDelete.new(params)
      self:ExecuteCmd(cmd)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_rename_ctl] = function(eventName, param)
      local params = self:CreateCmdCommParam()
      params.stateIndex = param.stateIndex
      params.oldData = {
        name = model:GetStateName(param.stateIndex)
      }
      params.newData = {
        name = param.name
      }
      local cmd = ClassList.UIEditorCmdStateRename.new(params)
      self:ExecuteCmd(cmd)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set] = function(eventName, param)
      model:SetPageState(param.stateIndex)
      self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, nil)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_node_syn] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        local cmd = ClassList.UIEditorCmdStateSync.new(params)
        self:ExecuteCmd(cmd)
      end
      ShowGameTips(GetS(100985), 3)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_iscrop_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        local cmd = ClassList.UIEditorCmdCrop.new(params)
        params.oldData = {
          overflowType = curNode.attrs.overflowType
        }
        params.newData = {overflowType = param}
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_keyboardtype_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        local cmd = ClassList.UIEditorCmdInputKeyType.new(params)
        params.oldData = {
          keyboardType = curNode.attrs.keyboardType
        }
        params.newData = {keyboardType = param}
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_left] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_left)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_right] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_right)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_left] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_left)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_right] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_right)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_left] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_left)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_right] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_right)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_center] = function(eventName, param)
      self:AlignNode(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_center)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_stretch_width] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode and curNode.parent then
        self:Stretch(curNode, 0, curNode.attrs.y, curNode.parent.attrs.width, curNode.attrs.height)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_stretch_height] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode and curNode.parent then
        self:Stretch(curNode, curNode.attrs.x, 0, curNode.attrs.width, curNode.parent.attrs.height)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_stretch_all] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode and curNode.parent then
        self:Stretch(curNode, 0, 0, curNode.parent.attrs.width, curNode.parent.attrs.height)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_revoke] = function(eventName, param)
      self:Revoke()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_cancelrevoke] = function(eventName, param)
      self:CancelRevoke()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_btn_key_bind_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          keyCode = self.model:getNodeBindKey(params.id)
        }
        params.newData = {keyCode = param}
        local cmd = ClassList.UIEditorCmdKeyBind.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_layer_color] = function(eventName, param)
      model:setKeyVal(UIEditorDef.SET_VAL_KEY.project_bg_color, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_become_template] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local tmpModel, recordType = GetInst("UIEditorModelManager"):addNewTemplateProject(param.name, curNode.pDevUINode, param.isOfficial)
        if tmpModel then
          if curNode.pComponentNode then
            local path = UIEditorDef.TEMPLATE_USER_PATH .. tmpModel.data.uiid .. "/showPic.png_"
            if recordType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
              path = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. tmpModel.data.uiid .. ".png"
            end
            UIEditorMgr:SnapShot2Node(tolua.cast(curNode.pComponentNode.rootNode, "fairygui::GObject"), path, -1, -1, 256, 140)
          end
          if recordType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
            local eventNode = self.editorNode.eventNode
            GetInst("MiniUIScheduler"):reg(eventNode, function()
              tmpModel.data.pUIProject:OnCutPic()
            end, 0.2, 0, 0, false)
          end
          if recordType ~= UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
            self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.snap_shoot_template)
          end
          local str = param.isOfficial and GetS(55744) or GetS(55745)
          ShowGameTips(str)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_add_template_node_ctl] = function(eventName, param)
      local params = self:CreateCmdCommParam()
      params.midPos = rootNode:getMidpos()
      params.projectId = param.id
      params.isAddToRoot = param.isAddToRoot
      params.isOfficial = param.isOfficial
      local cmd = ClassList.UIEditorCmdAddTemplateNode.new(params)
      self:ExecuteCmd(cmd)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_flip_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          flip = curNode.attrs.flip
        }
        params.newData = {flip = param}
        local cmd = ClassList.UIEditorCmdFlip.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale9Grid_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          scale9GridSwitch = curNode.attrs.scale9GridSwitch,
          scale9GridX = curNode.attrs.scale9GridX,
          scale9GridY = curNode.attrs.scale9GridY,
          scale9GridWidth = curNode.attrs.scale9GridWidth,
          scale9GridHeight = curNode.attrs.scale9GridHeight
        }
        params.newData = {
          scale9GridSwitch = param.scale9GridSwitch,
          scale9GridX = param.scale9GridX,
          scale9GridY = param.scale9GridY,
          scale9GridWidth = param.scale9GridWidth,
          scale9GridHeight = param.scale9GridHeight
        }
        local cmd = ClassList.UIEditorCmdScale9Grid.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_type_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        if curNode.attrs.sizeRelation == param then
          return
        end
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          relationType = curNode.attrs.sizeRelation
        }
        params.newData = {relationType = param}
        local cmd = ClassList.UIEditorCmdSizeRelation.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local cfg = {
          curNode.attrs.widthIsPer,
          curNode.attrs.heightIsPer,
          curNode.attrs.posXIsPer,
          curNode.attrs.posYIsPer
        }
        local value = cfg[param.index]
        local params = self:CreateCmdCommParam(curNode.id)
        params.oldData = {
          index = param.index,
          value = value
        }
        params.newData = {
          index = param.index,
          value = not value
        }
        local cmd = ClassList.UIEditorCmdRelationValueIsPer.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_relation_value_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        local oldParam = {}
        oldParam.width, oldParam.widthIsPer = curNode:GetSizeToParentWidth()
        oldParam.height, oldParam.heightIsPer = curNode:GetSizeToParentWidth()
        params.oldData = oldParam
        params.newData = param
        local cmd = ClassList.UIEditorCmdSizeToParent.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_type_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        local oldParam = {}
        oldParam.relation1 = curNode.attrs.relation[1]
        oldParam.relation2 = curNode.attrs.relation[2]
        params.oldData = oldParam
        local newParam = {}
        if param == 1 then
          newParam.relation1 = 0
          newParam.relation2 = 0
        else
          newParam.relation1 = 2
          newParam.relation2 = 2
        end
        params.newData = newParam
        local cmd = ClassList.UIEditorCmdPosRelation.new(params)
        self:ExecuteCmd(cmd)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_relation_value_ctl] = function(eventName, param)
      local curNode = model:getCurrentNodeData()
      if curNode then
        local params = self:CreateCmdCommParam(curNode.id)
        local oldParam = {}
        oldParam.x, oldParam.posXIsPer = curNode:GetPosToParentX()
        oldParam.y, oldParam.posYIsPer = curNode:GetPosToParentY()
        params.oldData = oldParam
        params.newData = param
        local cmd = ClassList.UIEditorCmdPosToParent.new(params)
        self:ExecuteCmd(cmd)
      end
    end
  }
  return switch
end

function UIEditorCtrl:AlignNode(alignType)
  local curNode = self.model:getCurrentNodeData()
  if curNode and curNode.parent then
    local x = 0
    local y = 0
    if alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_right then
      x = curNode.parent.attrs.width - curNode.attrs.width
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top then
      x = (curNode.parent.attrs.width - curNode.attrs.width) / 2
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_left then
      y = (curNode.parent.attrs.height - curNode.attrs.height) / 2
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_right then
      x = curNode.parent.attrs.width - curNode.attrs.width
      y = (curNode.parent.attrs.height - curNode.attrs.height) / 2
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom then
      x = (curNode.parent.attrs.width - curNode.attrs.width) / 2
      y = curNode.parent.attrs.height - curNode.attrs.height
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_left then
      y = curNode.parent.attrs.height - curNode.attrs.height
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_right then
      x = curNode.parent.attrs.width - curNode.attrs.width
      y = curNode.parent.attrs.height - curNode.attrs.height
    elseif alignType == UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_center then
      x = (curNode.parent.attrs.width - curNode.attrs.width) / 2
      y = (curNode.parent.attrs.height - curNode.attrs.height) / 2
    end
    local params = self:CreateCmdCommParam(curNode.id)
    params.oldData = {
      x = curNode.attrs.x,
      y = curNode.attrs.y
    }
    params.newData = {x = x, y = y}
    local cmd = ClassList.UIEditorCmdPos.new(params)
    self:ExecuteCmd(cmd)
  end
end

function UIEditorCtrl:Stretch(curNode, x, y, width, height)
  local paramsPos = self:CreateCmdCommParam(curNode.id)
  paramsPos.oldData = {
    x = curNode.attrs.x,
    y = curNode.attrs.y
  }
  paramsPos.newData = {x = x, y = y}
  local cmdPos = ClassList.UIEditorCmdPos.new(paramsPos)
  local paramsSize = self:CreateCmdCommParam(curNode.id)
  paramsSize.oldData = {
    width = curNode.attrs.width,
    height = curNode.attrs.height
  }
  paramsSize.newData = {width = width, height = height}
  local cmdSize = ClassList.UIEditorCmdSize.new(paramsSize)
  local params = self:CreateCmdCommParam(curNode.id)
  params.cmdList = {}
  table.insert(params.cmdList, cmdPos)
  table.insert(params.cmdList, cmdSize)
  local cmd = ClassList.UIEditorCmdList.new(params)
  self:ExecuteCmd(cmd)
end

function UIEditorCtrl:ChangeChooseNode(param)
  if type(param) ~= "table" then
    print("param error! need table !!!!", debug.traceback())
  end
  if UIEditorDef.UIEDITOR_STATUS.stateChoose == self.editorMode then
    return
  end
  local id = param.id
  local rootNode = self.editorNode
  local model = self.model
  if id and UIEditorDef.UIEDITOR_STATUS.choose == self.editorMode then
    local nodeData = model:getNodeById(id)
    if nodeData == nil or not GetInst("UIEditorInfo"):canChoose(nodeData.uiType) then
      return
    end
  end
  local curNodeData = model:getCurrentNodeData()
  if curNodeData and curNodeData.pComponentNode then
    if id ~= curNodeData.id then
      curNodeData.pComponentNode:removeChoose()
    else
      return
    end
  end
  model:setCurrentNode(id)
  local newNodeData = model:getCurrentNodeData()
  if newNodeData and newNodeData.pComponentNode and not param.noBeChoose then
    newNodeData.pComponentNode:beChoose(self.editorMode == UIEditorDef.UIEDITOR_STATUS.choose)
  end
  self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.choose_ui_data_ok, id)
end

function UIEditorCtrl:addScriptLogic(param)
  GetInst("UIEditorInfo"):addCallBackTrace(function()
    local uiid = param.pid
    if uiid ~= "" then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/commonTexture"
      })
      GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen", {
        OpenUIID = uiid,
        btnid = param.btnid,
        leftTabBtnIndex = param.leftTabBtnIndex,
        disableOperateUI = true,
        hideTrigger = param.hideTrigger
      })
      if param.btnid then
        local prefabCfgStr = string.gsub(PrefabBlockCfg_UiEditBtnTriggerNew, "##VAL1##", tostring(param.btnid))
        local prefabCfgTab = PrefabBlockCfg_StringToTable(prefabCfgStr)
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CREATE_PREFAB_BLOCKS, prefabCfgTab)
      end
    end
  end)
  self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked, {isTouchScript = true})
end

function UIEditorCtrl:OpenCustom(param)
  GetInst("UIEditorInfo"):addCallBackTrace(function()
    local uiid = param.pid
    if uiid ~= "" then
      GetInst("UIManager"):Open("ResourceCenter", {
        OpenUIID = uiid,
        UpdateView = true,
        lockUpPic = true
      })
    end
  end)
  self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked)
  local interval = 0.3
  self.UpPicKey = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("MiniUIScheduler"):unreg(self.UpPicKey)
    self.UpPicKey = nil
    GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):OnUploadPic()
  end, interval, 0, nil, false)
end

function UIEditorCtrl:setVisibleCtrl(param)
  if param then
    local visible = param.attrs.visible
    if param.id and self.model:isMainUI(param.id) then
      self.model:setMainUIVisible(param.uiType, visible)
    else
      local nodeData = self.model:getNodeById(param.id)
      if nodeData then
        nodeData.pComponentNode:setVisible(visible)
        nodeData:SetNodeVisible(visible)
      end
    end
  end
end

function UIEditorCtrl:calPropertySide()
  local model = self.model
  local curNode = model:getCurrentNodeData()
  if curNode then
    local curSile = GetInst("UIEditorInfo"):getSideStatus()
    local rootNode = curNode.pComponentNode.rootNode
    local leftTopPos = rootNode:localToGlobal({x = 0, y = 0})
    local rightBottom = rootNode:localToGlobal({
      x = curNode.attrs.width,
      y = curNode.attrs.height
    })
    local rootWidth, rootHeight = model:getUINodeData().attrs.width, model:getUINodeData().attrs.height
    local leftOffset = leftTopPos.x
    local rightOffset = rootWidth - rightBottom.x
    local minWidth = leftOffset <= rightOffset and leftOffset or rightOffset
    if minWidth < 460 then
      local newStatus = leftOffset == minWidth and UIEditorDef.SIDE_STATUS.normal or UIEditorDef.SIDE_STATUS.switch
      GetInst("UIEditorInfo"):setSideStatus(newStatus)
      self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.toggle_main_ui_side_step2, newStatus)
    end
  end
end

function UIEditorCtrl:calPropertySideTimer()
  if self.calSideTimer then
    return
  end
  local eventNode = self.editorNode.eventNode
  self.calSideTimer = GetInst("MiniUIScheduler"):reg(eventNode, function()
    self:calPropertySide()
    self.calSideTimer = nil
  end, 0.5, 0, 0, false)
end

function UIEditorCtrl:changeChildAttrBySizeChange(nodeData)
  local model = self.model
  local curNode = nodeData or model:getCurrentNodeData()
  if curNode and curNode.children then
    for index, childNodeData in ipairs(curNode.children) do
      if childNodeData.pComponentNode then
        local size = childNodeData.pComponentNode.rootNode:getSize()
        childNodeData.attrs.width = size.width
        childNodeData.attrs.height = size.height
        childNodeData.pComponentNode.rootNode:setSize(size.width, size.height)
        childNodeData.pDevUINode:SetWidth(size.width)
        childNodeData.pDevUINode:SetHeight(size.height)
        local pos = childNodeData.pComponentNode.rootNode:getPosition()
        if childNodeData:SyncToAbsolutePos() then
          pos.x = childNodeData.attrs.x
          pos.y = childNodeData.attrs.y
        end
        childNodeData.attrs.x = pos.x
        childNodeData.attrs.y = pos.y
        childNodeData.pComponentNode:setPosition(pos.x, pos.y)
        childNodeData.pDevUINode:SetX(pos.x)
        childNodeData.pDevUINode:SetY(pos.y)
        self:changeChildAttrBySizeChange(childNodeData)
      end
    end
  end
end

function UIEditorCtrl:SyncRelation(nodeData)
  if not nodeData then
    return
  end
  nodeData:SyncToRelativePos()
  nodeData:SyncToRelativeSize()
  local children = nodeData.children or {}
  for _, child in ipairs(children) do
    self:SyncRelation(child)
  end
end

function UIEditorCtrl:ExecuteCmd(cmd)
  self.UIEditorCmdManager:ExecuteCmd(cmd)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_revoke, {
    isCanRevoke = self.UIEditorCmdManager:IsCanRevoke(),
    isCanCancelRevoke = self.UIEditorCmdManager:IsCanCancelRevoke()
  })
end

function UIEditorCtrl:Revoke()
  self.UIEditorCmdManager:Revoke()
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_revoke, {
    isCanRevoke = self.UIEditorCmdManager:IsCanRevoke(),
    isCanCancelRevoke = self.UIEditorCmdManager:IsCanCancelRevoke()
  })
end

function UIEditorCtrl:CancelRevoke()
  self.UIEditorCmdManager:CancelRevoke()
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_revoke, {
    isCanRevoke = self.UIEditorCmdManager:IsCanRevoke(),
    isCanCancelRevoke = self.UIEditorCmdManager:IsCanCancelRevoke()
  })
end

function UIEditorCtrl:CreateCmdCommParam(id)
  local params = {}
  params.id = id
  params.optState = self.model:GetCurrentState()
  params.editorCtrl = self
  return params
end
