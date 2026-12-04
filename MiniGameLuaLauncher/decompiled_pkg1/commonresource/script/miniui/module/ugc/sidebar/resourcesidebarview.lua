local ResourceSidebarView = Class("ResourceSidebarView", ClassList.UIBaseView)

function ResourceSidebarView:Create(param)
  return ClassList.ResourceSidebarView.new(param)
end

function ResourceSidebarView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(4)
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets = {}
    self.widgets.resFrame = self.root:getChild("resFrame")
    self.widgets.objFrame = self.root:getChild("objFrame")
    self.widgets.moreFrame = self.root:getChild("moreFrame")
    self.widgets.playFrame = self.root:getChild("playFrame")
    self.widgets.paramFrame = self.root:getChild("paramFrame")
    self.widgets.addModel = self.root:getChild("addModel")
    self.widgets.componentSelector = self.root:getChild("componentSelector")
    self.widgets.componentSearch = self.root:getChild("componentSearch")
    self.widgets.paramSelector = self.root:getChild("paramSelector")
    self.widgets.bgmask = self.root:getChild("bgmask")
    self.widgets.mask = self.root:getChild("mask")
    self.widgets.searchFrame = self.root:getChild("search")
    self.widgets.inspectorFrame = self.root:getChild("sceneNodeInspector")
    self.widgets.objFilterPanel = self.root:getChild("objFilterPanel")
    self.widgets.triggerobjMenu = self.root:getChild("objmenu")
    self.widgets.triggerobjMenu_rename = self.widgets.triggerobjMenu:getChild("rename")
    self.widgets.triggerobjMenu_copy = self.widgets.triggerobjMenu:getChild("copy")
    self.widgets.triggerobjMenu_delete = self.widgets.triggerobjMenu:getChild("delete")
    self.widgets.triggerobjMenu_copyid = self.widgets.triggerobjMenu:getChild("copyid")
    local title = self.widgets.triggerobjMenu_copyid:getChild("title")
    title:setText(GetS(300163) .. "ID")
    self.widgets.componentMenu = self.root:getChild("componentMenu")
    self.widgets.componentMenu_delete = self.widgets.componentMenu:getChild("delete")
    self.widgets.triggerobjRenameView = self.root:getChild("renameview")
    self.widgets.triggerobjRenameView_sure = self.widgets.triggerobjRenameView:getChild("button_sure")
    self.widgets.triggerobjRenameView_close = self.widgets.triggerobjRenameView:getChild("button_close")
    self.widgets.triggerobjRenameView_editbox = self.widgets.triggerobjRenameView:getChild("edit")
    self.widgets.controller = {}
    self.widgets.controller.res = self.root:getController("resFade")
    self.widgets.controller.res:setSelectedIndex(0)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.resFrame, UIEventType_GearStop, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_resframe_gear_stop)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjMenu_rename, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_objmenu_rename)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjMenu_copy, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_objmenu_copy)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjMenu_delete, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_objmenu_delete)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjMenu_copyid, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_objmenu_copyid)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.componentMenu_delete, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Component_Delete)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjRenameView_sure, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_rename_close, true)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjRenameView_close, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_rename_close, false)
    end)
  end
end

function ResourceSidebarView:ShowMask()
  if self.widgets.mask then
    self.widgets.mask:setVisible(true)
  end
end

function ResourceSidebarView:HideMask()
  if self.widgets.mask then
    self.widgets.mask:setVisible(false)
  end
end

function ResourceSidebarView:ShowBGMask()
  if self.widgets.bgmask then
    self.widgets.bgmask:setVisible(true)
    local n3 = self.widgets.bgmask:getChild("n3")
    n3:setVisible(true)
    n3:setAlpha(0.5)
  end
end

function ResourceSidebarView:HideBGMask()
  if self.widgets.bgmask then
    self.widgets.bgmask:setVisible(false)
  end
end

function ResourceSidebarView:CloseSearch()
  if self.widgets.searchFrame then
    self.widgets.searchFrame:setVisible(false)
  end
end

function ResourceSidebarView:ShowObjMenu(param)
  self.widgets.triggerobjMenu:setVisible(true)
  local width = self.widgets.triggerobjMenu:getWidth()
  local height = self.widgets.triggerobjMenu:getHeight()
  local fullScreenSize = UIEditorDef:getRootSize()
  local y = param.y
  if param.y + height > fullScreenSize.height then
    y = param.y - height
  end
  self.widgets.triggerobjMenu:setPosition(param.x - width, y)
  local curController = self.widgets.triggerobjMenu:getController("c1")
  if curController then
    curController:setSelectedIndex(0)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggerobjMenu, UIEventType_Exit, function()
    if self.triggerobjMenuKey then
      GetInst("MiniUIScheduler"):unreg(self.triggerobjMenuKey)
      self.triggerobjMenuKey = nil
    end
  end)
  if param.btn then
    GetInst("MiniUIEventDispatcher"):addEventListener(param.btn, UIEventType_Exit, function()
      if self.triggerobjMenuKey then
        GetInst("MiniUIScheduler"):unreg(self.triggerobjMenuKey)
        self.triggerobjMenuKey = nil
        param.btn = nil
      end
    end)
  end
  if self.triggerobjMenuKey then
    GetInst("MiniUIScheduler"):unreg(self.triggerobjMenuKey)
    self.triggerobjMenuKey = nil
  end
  self.triggerobjMenuKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if param.btn then
      local pos = param.btn:localToGlobal({x = 0, y = 0})
      pos.x = pos.x + param.btn:getWidth()
      pos.y = pos.y + param.btn:getHeight()
      local width = self.widgets.triggerobjMenu:getWidth()
      local height = self.widgets.triggerobjMenu:getHeight()
      local fullScreenSize = UIEditorDef:getRootSize()
      local y = pos.y
      if pos.y + height > fullScreenSize.height then
        y = pos.y - height
      end
      self.widgets.triggerobjMenu:setPosition(pos.x - width, y)
    end
  end, 0.1, 36000, 0, false)
end

function ResourceSidebarView:CloseObjMenu()
  if self.widgets.triggerobjMenu then
    self.widgets.triggerobjMenu:setVisible(false)
  end
  if self.triggerobjMenuKey then
    GetInst("MiniUIScheduler"):unreg(self.triggerobjMenuKey)
    self.triggerobjMenuKey = nil
  end
end

function ResourceSidebarView:ShowComponentMenu(param)
  self.widgets.componentMenu:setVisible(true)
  local width = self.widgets.componentMenu:getWidth()
  local height = self.widgets.componentMenu:getHeight()
  local fullScreenSize = UIEditorDef:getRootSize()
  local pos = param.btn:localToGlobal({x = 0, y = 0})
  pos.x = pos.x + param.btn:getWidth()
  pos.y = pos.y + param.btn:getHeight()
  local y = pos.y
  if pos.y + height > fullScreenSize.height then
    y = pos.y - height
  end
  self.widgets.componentMenu:setPosition(pos.x - width, y)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.componentMenu, UIEventType_Exit, function()
    if self.componentMenuKey then
      GetInst("MiniUIScheduler"):unreg(self.componentMenuKey)
      self.componentMenuKey = nil
    end
  end)
  if param.btn then
    GetInst("MiniUIEventDispatcher"):addEventListener(param.btn, UIEventType_Exit, function()
      if self.componentMenuKey then
        GetInst("MiniUIScheduler"):unreg(self.componentMenuKey)
        self.componentMenuKey = nil
        param.btn = nil
      end
    end)
  end
  if self.componentMenuKey then
    GetInst("MiniUIScheduler"):unreg(self.componentMenuKey)
    self.componentMenuKey = nil
  end
  self.componentMenuKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if param.btn then
      local pos = param.btn:localToGlobal({x = 0, y = 0})
      pos.x = pos.x + param.btn:getWidth()
      pos.y = pos.y + param.btn:getHeight()
      local width = self.widgets.componentMenu:getWidth()
      local height = self.widgets.componentMenu:getHeight()
      local fullScreenSize = UIEditorDef:getRootSize()
      local y = pos.y
      if pos.y + height > fullScreenSize.height then
        y = pos.y - height
      end
      self.widgets.componentMenu:setPosition(pos.x - width, y)
    end
  end, 0.1, 36000, 0, false)
end

function ResourceSidebarView:CloseComponentMenu()
  if self.widgets.componentMenu then
    self.widgets.componentMenu:setVisible(false)
  end
  if self.componentMenuKey then
    GetInst("MiniUIScheduler"):unreg(self.componentMenuKey)
    self.componentMenuKey = nil
  end
end

function ResourceSidebarView:ShowRenameView()
  if self.widgets.triggerobjRenameView then
    self.widgets.triggerobjRenameView:setVisible(true)
  end
end

function ResourceSidebarView:CloseRenameView()
  if self.widgets.triggerobjRenameView then
    self.widgets.triggerobjRenameView:setVisible(false)
  end
end

function ResourceSidebarView:SetTextRenameViewEditBox(str)
  if self.widgets.triggerobjRenameView_editbox then
    self.widgets.triggerobjRenameView_editbox:setText(str)
  end
end

function ResourceSidebarView:GetTextRenameViewEditBox()
  if self.widgets.triggerobjRenameView_editbox then
    return self.widgets.triggerobjRenameView_editbox:getText()
  end
  return ""
end

function ResourceSidebarView:RefreshItemIcon(gloaderComponent, itemData)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" or type(itemData) ~= "table" then
    return
  end
  if not itemData.firstClassify or not itemData.secondClassify then
    return
  end
  local firstClassifyID = itemData.firstClassify
  local secondClassify = itemData.secondClassify
  gloaderComponent:setCustomData("")
  if firstClassifyID == SceneEditorResourceDef.firstClassType.block or firstClassifyID == SceneEditorResourceDef.firstClassType.item or firstClassifyID == SceneEditorResourceDef.firstClassType.play or firstClassifyID == SceneEditorResourceDef.firstClassType.actor or firstClassifyID == SceneEditorResourceDef.firstClassType.object then
    if not itemData.resourceID then
      return
    end
    if firstClassifyID == SceneEditorResourceDef.firstClassType.object then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_icon"
      })
      if GetInst("SceneTreeInterface"):IsOfficialPrefabClassify(secondClassify) then
        if itemData.resourceIcon then
          local prefabIconPath = "ui://ugc_icon/" .. itemData.resourceIcon
          gloaderComponent:setIcon(prefabIconPath)
        end
      else
        local info = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(itemData.resourceID)
        if info then
          info:SetGloderIcon(gloaderComponent)
        else
          gloaderComponent:setIcon("ui://ugc_icon/prefabCommon")
        end
      end
    elseif itemData.uuid and itemData.InvolvedID and firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
      MiniuiSetActorIcon(gloaderComponent, itemData.InvolvedID)
    elseif firstClassifyID == SceneEditorResourceDef.firstClassType.actor and GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
      MiniuiSetActorIcon(gloaderComponent, itemData.resourceID)
    else
      local def = ItemDefCsv:get(itemData.resourceID)
      if def == nil then
        return
      end
      local srcId = GetBlockSrcID(def.ID)
      if IsDyeableBlockLua(srcId) then
        local defaultid = GetDefaultBlockId2(srcId)
        MiniuiSetItemIcon(defaultid or srcId, gloaderComponent, true)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = itemData.colorValue or 0
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
        end
        gloaderComponent:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      else
        MiniuiSetItemIcon(def.ID, gloaderComponent, true)
        gloaderComponent:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.buff then
    if not itemData.resourceIcon then
      return
    end
    local iconLibDef = DefMgr:getIconLibDef(itemData.resourceIcon)
    if iconLibDef then
      local bufIconPath = ""
      local buffFilePath = SceneEditorResourceDef.statusIconFilePath[iconLibDef.Type]
      if buffFilePath then
        bufIconPath = "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
      end
      if bufIconPath then
        gloaderComponent:setIcon(bufIconPath)
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.craft or firstClassifyID == SceneEditorResourceDef.firstClassType.furnace then
    if not itemData.resourceIcon then
      return
    end
    local furnaceIconName = itemData.resourceIcon
    if furnaceIconName then
      MiniuiSetItemIcon(furnaceIconName, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.npcPlot then
    if not itemData.resourceIcon then
      return
    end
    local plotIconName = itemData.resourceIcon
    local delimiterIndex = string.find(plotIconName, "_")
    if delimiterIndex == nil then
      MiniuiSetItemIcon(200, gloaderComponent)
      return
    end
    local plotId = string.sub(plotIconName, delimiterIndex + 1, -1)
    if plotId == nil then
      return
    end
    if string.find(plotIconName, "mob") then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLOT_ACTOR_ICON_PATH .. plotId .. SceneEditorResourceDef.defaultResPath.PICTURE_SUFFIX)
    else
      MiniuiSetItemIcon(plotId, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.UI then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.music then
    if not itemData.resType then
      return
    end
    local audioType = itemData.resType
    if audioType == CUSTOM_SOUND_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_COMMON_DEFAULT_PIC)
    elseif audioType == CUSTOM_MIDI_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_MIDI_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.modPackage then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    elseif itemData.resourceIcon and gFunc_isFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.motion then
    if not (itemData.fileName and ARMotionCapture) or not ARMotionCapture.GetSingleMotionData then
      return
    end
    local motionData = ARMotionCapture:GetSingleMotionData(itemData.fileName)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_GROUP_DEFAULT_PIC)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_SINGLE_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    if not itemData.resId then
      return
    end
    local customPictureId = itemData.resId
    if customPictureId then
      MiniuiSetCustomPicIcon(gloaderComponent, customPictureId)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.UNKOWN_DEFAULT_PIC)
    end
  end
end

function ResourceSidebarView:UpdateTypeUI(type, index, item, data)
  local typeStr = {
    "block",
    "monster",
    "props",
    "play",
    "custom"
  }
  local str = typeStr[type]
  if not str or not index then
    return
  end
end

function ResourceSidebarView:ShowFrame(index)
  self.widgets.resFrame:setVisible(index == SceneEditorUIDef.MAIN_TAB.TYPE_RES)
  self.widgets.objFrame:setVisible(index == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
  self.widgets.moreFrame:setVisible(index == SceneEditorUIDef.MAIN_TAB.TYPE_MORE)
  self.widgets.playFrame:setVisible(index == SceneEditorUIDef.MAIN_TAB.TYPE_PLAY)
  self.widgets.paramFrame:setVisible(index == SceneEditorUIDef.MAIN_TAB.OBJ_COMPONENTLIST)
  self.widgets.controller.res:setSelectedIndex(0)
  self:HideBGMask()
  if index ~= SceneEditorUIDef.MAIN_TAB.OBJ_COMPONENTLIST then
    local objOperateFrame = GetInst("MiniUIManager"):GetUI("ObjOperateFrameAutoGen")
    if not (objOperateFrame and objOperateFrame.ctrl) or not objOperateFrame.ctrl.view then
      return
    end
    objOperateFrame.ctrl.view:SetEditBtnSelected(false)
  end
end

function ResourceSidebarView:HideAllFrame()
  self.widgets.resFrame:setVisible(false)
  self.widgets.objFrame:setVisible(false)
  self.widgets.moreFrame:setVisible(false)
  self.widgets.playFrame:setVisible(false)
  self.widgets.paramFrame:setVisible(false)
  self:CloseSearch()
  self:HideBGMask()
  local objOperateFrame = GetInst("MiniUIManager"):GetUI("ObjOperateFrameAutoGen")
  if not (objOperateFrame and objOperateFrame.ctrl) or not objOperateFrame.ctrl.view then
    return
  end
  objOperateFrame.ctrl.view:SetEditBtnSelected(false)
end

function ResourceSidebarView:ResFrameFadeIn()
  threadpool:work(function()
    if self.widgets.controller.res then
      self.widgets.controller.res:setSelectedIndex(1)
      threadpool:wait(0.1)
      self.widgets.resFrame:setVisible(true)
      threadpool:wait(0.1)
      self.widgets.controller.res:setSelectedIndex(0)
    end
  end)
end

function ResourceSidebarView:ResFrameFadeOut()
  self:HideBGMask()
  threadpool:work(function()
    if self.widgets.controller.res then
      self.widgets.controller.res:setSelectedIndex(0)
      threadpool:wait(0.1)
      self.widgets.controller.res:setSelectedIndex(1)
      threadpool:wait(0.1)
      self.widgets.resFrame:setVisible(false)
    end
  end)
end

function ResourceSidebarView:IsFrameVisible(index)
  if index == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
    return self.widgets.resFrame:isVisible()
  elseif index == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
    return self.widgets.objFrame:isVisible()
  elseif index == SceneEditorUIDef.MAIN_TAB.TYPE_MORE then
    return self.widgets.moreFrame:isVisible()
  end
  return false
end

function ResourceSidebarView:OnRenameEditLostFocus()
  local text = self.widgets.triggerobjRenameView_editbox:getText()
  text = DefMgr:filterString(text)
  self.widgets.triggerobjRenameView_editbox:setText(text)
end
